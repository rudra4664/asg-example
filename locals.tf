locals {
  common_tags = {
    Project     = var.name
    Environment = "example"
    ManagedBy   = "terraform"
  }

  asg_launch_template = {
    name        = "${var.name}-lt"
    description = "Example launch template covering the full launch_template surface."

    update_default_version = true

    image_id      = var.ami_id
    instance_type = "t3.small"
    key_name      = var.key_name

    vpc_security_group_ids = var.security_group_ids

    iam_instance_profile_name = var.iam_instance_profile_name

    disable_api_stop                     = false
    disable_api_termination              = false
    ebs_optimized                        = true
    instance_initiated_shutdown_behavior = "terminate"

    monitoring_enabled = true

    user_data = base64encode(<<-EOF
      #!/bin/bash
      set -euxo pipefail
      echo "Example instance provisioned by tf-aws-asg-module" > /etc/motd
    EOF
    )

    tags = merge(local.common_tags, { Name = "${var.name}-lt" })

    metadata_options = {
      http_endpoint               = "enabled"
      http_put_response_hop_limit = 2
      http_protocol_ipv6          = "disabled"
      instance_metadata_tags      = "enabled"
    }

    maintenance_options = {
      auto_recovery = "default"
    }

    private_dns_name_options = {
      enable_resource_name_dns_a_record    = true
      enable_resource_name_dns_aaaa_record = false
      hostname_type                        = "ip-name"
    }

    license_specification = [
      { license_configuration_arn = var.license_configuration_arn }
    ]

    block_device_mappings = [
      {
        device_name = "/dev/xvda"

        ebs = {
          delete_on_termination = true
          encrypted             = true
          volume_size           = 20
          volume_type           = "gp3"
          throughput            = 150
          iops                  = 3000
        }
      }
    ]

    network_interfaces = [
      {
        associate_public_ip_address = false
        delete_on_termination       = true
        device_index                = 0
        interface_type              = "interface"
        security_groups             = var.security_group_ids
        ipv6_address_count          = 0

        ena_srd_specification = {
          ena_srd_enabled = true

          ena_srd_udp_specification = {
            ena_srd_udp_enabled = true
          }
        }
      }
    ]

    cpu_options = {
      core_count       = 1
      threads_per_core = 2
      amd_sev_snp      = "disabled"
    }

    credit_specification = {
      cpu_credits = "unlimited"
    }

    capacity_reservation_specification = {
      capacity_reservation_target = {
        capacity_reservation_id = "cr-0123456789abcdef0"
      }
    }

    placement = {
      tenancy = "default"
    }

    hibernation_options = {
      configured = false
    }

    enclave_options = {
      enabled = false
    }

    tag_specifications = {
      instance = merge(local.common_tags, { Name = "${var.name}-instance" })
      volume   = local.common_tags
    }
  }

  asg_autoscaling_group = {
    name = "${var.name}-asg"

    min_size                = 2
    max_size                = 6
    desired_capacity        = 3
    desired_capacity_type   = "units"
    default_instance_warmup = 120

    vpc_zone_identifier = var.subnet_ids
    capacity_rebalance  = true
    default_cooldown    = 300

    health_check_grace_period = 300
    health_check_type         = "ELB"
    force_delete              = false

    termination_policies = ["OldestLaunchTemplate", "Default"]

    metrics_granularity = "1Minute"
    enabled_metrics = [
      "GroupMinSize",
      "GroupMaxSize",
      "GroupDesiredCapacity",
      "GroupInServiceInstances",
      "GroupTotalInstances",
    ]

    wait_for_capacity_timeout = "10m"
    min_elb_capacity          = 1
    protect_from_scale_in     = false
    max_instance_lifetime     = 2592000

    tags = merge(local.common_tags, { Name = "${var.name}-asg" })

    warm_pool = {
      enabled                     = true
      pool_state                  = "Stopped"
      min_size                    = 1
      instance_reuse              = true
      max_group_prepared_capacity = 3
    }

    instance_refresh = {
      strategy               = "Rolling"
      triggers               = ["tag"]
      min_healthy_percentage = 90
      instance_warmup        = 120
    }

    mixed_instances_policy = {
      instances_distribution = {
        on_demand_allocation_strategy            = "prioritized"
        on_demand_base_capacity                  = 1
        on_demand_percentage_above_base_capacity = 25
        spot_allocation_strategy                 = "capacity-optimized"
      }

      launch_template = {
        override = [
          { instance_type = "t3.small" },
          { instance_type = "t3.medium" },
          { instance_type = "t3a.medium" },
        ]
      }
    }

    initial_lifecycle_hook = [
      {
        name                    = "${var.name}-launch-hook"
        default_result          = "CONTINUE"
        heartbeat_timeout       = 300
        lifecycle_transition    = "autoscaling:EC2_INSTANCE_LAUNCHING"
        notification_target_arn = var.lifecycle_hook_notification_target_arn
        role_arn                = var.lifecycle_hook_role_arn
      }
    ]

    instance_maintenance_policy = {
      min_healthy_percentage = 90
      max_healthy_percentage = 120
    }

    traffic_source = [
      { identifier = var.target_group_arn, type = "elb" },
      { identifier = var.vpc_lattice_target_group_arn, type = "vpc-lattice" },
    ]

    timeouts = {
      update = "20m"
      delete = "20m"
    }
  }

  asg_autoscaling_policy = {
    name        = "${var.name}-target-tracking"
    policy_type = "TargetTrackingScaling"

    target_tracking_configuration = [
      {
        predefined_metric_specification = {
          predefined_metric_type = "ASGAverageCPUUtilization"
        }

        target_value     = 60
        disable_scale_in = false
      },
    ]
  }

  asg_scheduled_action = {
    name             = "${var.name}-scale-up-business-hours"
    min_size         = 3
    max_size         = 8
    desired_capacity = 4
    recurrence       = "0 8 * * MON-FRI"
    time_zone        = "America/New_York"
  }

  asg_lifecycle_hook = {
    name                    = "${var.name}-terminate-hook"
    default_result          = "CONTINUE"
    heartbeat_timeout       = 300
    lifecycle_transition    = "autoscaling:EC2_INSTANCE_TERMINATING"
    notification_target_arn = var.lifecycle_hook_notification_target_arn
    role_arn                = var.lifecycle_hook_role_arn
  }

  asg_notifications = {
    notification_types = [
      "autoscaling:EC2_INSTANCE_LAUNCH",
      "autoscaling:EC2_INSTANCE_LAUNCH_ERROR",
      "autoscaling:EC2_INSTANCE_TERMINATE",
      "autoscaling:EC2_INSTANCE_TERMINATE_ERROR",
    ]
    topic_arn = var.sns_topic_arn
  }

  predictive_launch_template = {
    name          = "${var.name}-predictive-lt"
    image_id      = var.ami_id
    instance_type = "m5.large"
    key_name      = var.key_name

    vpc_security_group_ids = var.security_group_ids
    monitoring_enabled     = true

    instance_market_options = {
      market_type = "spot"

      spot_options = {
        spot_instance_type             = "persistent"
        instance_interruption_behavior = "stop"
      }
    }

    block_device_mappings = [
      {
        device_name = "/dev/xvda"

        ebs = {
          delete_on_termination = true
          volume_size           = 20
          volume_type           = "gp3"
        }
      }
    ]

    tags = merge(local.common_tags, { Name = "${var.name}-predictive-lt" })
  }

  predictive_autoscaling_group = {
    name = "${var.name}-predictive-asg"

    min_size          = 2
    max_size          = 10
    desired_capacity  = 3
    health_check_type = "EC2"

    vpc_zone_identifier = var.subnet_ids

    tags = merge(local.common_tags, { Name = "${var.name}-predictive-asg" })
  }

  predictive_autoscaling_policy = {
    name        = "${var.name}-predictive-scaling"
    policy_type = "PredictiveScaling"

    predictive_scaling_configuration = {
      mode                         = "ForecastAndScale"
      scheduling_buffer_time       = "300"
      max_capacity_breach_behavior = "IncreaseMaxCapacity"
      max_capacity_buffer          = "20"

      metric_specification = {
        target_value = 60

        predefined_metric_pair_specification = {
          predefined_metric_type = "ASGCPUUtilization"
        }
      }
    }
  }

  attribute_based_launch_template = {
    name     = "${var.name}-attr-lt"
    image_id = var.ami_id
    key_name = var.key_name

    vpc_security_group_ids = var.security_group_ids
    monitoring_enabled     = true

    tags = merge(local.common_tags, { Name = "${var.name}-attr-lt" })
  }

  attribute_based_autoscaling_group = {
    name = "${var.name}-attr-asg"

    desired_capacity_type = "vcpu"
    min_size              = 4
    max_size              = 16
    desired_capacity      = 8
    health_check_type     = "EC2"

    vpc_zone_identifier = var.subnet_ids

    tags = merge(local.common_tags, { Name = "${var.name}-attr-asg" })

    mixed_instances_policy = {
      instances_distribution = {
        on_demand_percentage_above_base_capacity = 0
        spot_allocation_strategy                 = "price-capacity-optimized"
      }

      launch_template = {
        override = [
          {
            instance_requirements = {
              vcpu_count = { min = 2, max = 4 }
              memory_mib = { min = 4096, max = 16384 }

              burstable_performance = "excluded"
              instance_generations  = ["current"]
              cpu_manufacturers     = ["intel", "amd"]
            }
          }
        ]
      }
    }
  }

  customized_metric_tracking_launch_template = {
    name          = "${var.name}-cmt-lt"
    image_id      = var.ami_id
    instance_type = "t3.small"
    key_name      = var.key_name

    vpc_security_group_ids = var.security_group_ids
    monitoring_enabled     = true

    tags = merge(local.common_tags, { Name = "${var.name}-cmt-lt" })
  }

  customized_metric_tracking_autoscaling_group = {
    name = "${var.name}-cmt-asg"

    min_size          = 2
    max_size          = 6
    desired_capacity  = 2
    health_check_type = "ELB"

    vpc_zone_identifier = var.subnet_ids
    target_group_arns   = [var.target_group_arn]

    tags = merge(local.common_tags, { Name = "${var.name}-cmt-asg" })
  }

  customized_metric_tracking_autoscaling_policy = {
    name        = "${var.name}-customized-metric-tracking"
    policy_type = "TargetTrackingScaling"

    target_tracking_configuration = [
      {
        customized_metric_specification = {
          metrics = [
            {
              id          = "m1"
              return_data = false

              metric_stat = {
                stat = "Sum"

                metric = {
                  metric_name = "RequestCountPerTarget"
                  namespace   = "AWS/ApplicationELB"

                  dimensions = [
                    { name = "TargetGroup", value = "targetgroup/example-tg/0123456789abcdef" }
                  ]
                }
              }
            },
            {
              id          = "m2"
              return_data = false

              metric_stat = {
                stat = "Average"

                metric = {
                  metric_name = "GroupInServiceInstances"
                  namespace   = "AWS/AutoScaling"

                  dimensions = [
                    { name = "AutoScalingGroupName", value = "${var.name}-cmt-asg" }
                  ]
                }
              }
            },
            {
              id          = "e1"
              label       = "RequestCountPerInstance"
              expression  = "m1 / m2"
              return_data = true
            },
          ]
        }

        target_value     = 500
        disable_scale_in = false
      },
    ]
  }
}
