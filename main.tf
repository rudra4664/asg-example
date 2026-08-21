module "asg" {
  source = "../../"

  launch_template    = local.asg_launch_template
  autoscaling_group  = local.asg_autoscaling_group
  autoscaling_policy = local.asg_autoscaling_policy
  scheduled_action   = local.asg_scheduled_action
  lifecycle_hook     = local.asg_lifecycle_hook
  notifications      = local.asg_notifications
}

module "asg_predictive_scaling" {
  source = "../../"

  launch_template    = local.predictive_launch_template
  autoscaling_group  = local.predictive_autoscaling_group
  autoscaling_policy = local.predictive_autoscaling_policy
}

module "asg_attribute_based_mixed_instances" {
  source = "../../"

  launch_template   = local.attribute_based_launch_template
  autoscaling_group = local.attribute_based_autoscaling_group
}

module "asg_customized_metric_tracking" {
  source = "../../"

  launch_template    = local.customized_metric_tracking_launch_template
  autoscaling_group  = local.customized_metric_tracking_autoscaling_group
  autoscaling_policy = local.customized_metric_tracking_autoscaling_policy
}
