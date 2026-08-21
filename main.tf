module "asg" {
  source = "../../"

  launch_template    = local.asg_launch_template
  autoscaling_group  = local.asg_autoscaling_group
  autoscaling_policy = local.asg_autoscaling_policy
  scheduled_action   = local.asg_scheduled_action
  lifecycle_hook     = local.asg_lifecycle_hook
  notifications      = local.asg_notification
  launch_template    = local.predictive_launch_template
  autoscaling_group  = local.predictive_autoscaling_group
  autoscaling_policy = local.predictive_autoscaling_policy
  launch_template   = local.attribute_based_launch_template
  autoscaling_group = local.attribute_based_autoscaling_group
  launch_template    = local.customized_metric_tracking_launch_template
  autoscaling_group  = local.customized_metric_tracking_autoscaling_group
  autoscaling_policy = local.customized_metric_tracking_autoscaling_policy
}
