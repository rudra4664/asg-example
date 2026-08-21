output "asg_resources" {
  description = "All resources created by the baseline example Auto Scaling Group."
  value       = module.asg.resources
}

output "asg_launch_template" {
  description = "Effective launch template id, arn, and version used by the baseline example."
  value       = module.asg.launch_template
}

output "predictive_scaling_resources" {
  description = "All resources created by the predictive scaling example Auto Scaling Group."
  value       = module.asg_predictive_scaling.resources
}

output "attribute_based_mixed_instances_resources" {
  description = "All resources created by the attribute-based mixed instances example Auto Scaling Group."
  value       = module.asg_attribute_based_mixed_instances.resources
}

output "customized_metric_tracking_resources" {
  description = "All resources created by the query-based (metric math) target tracking example Auto Scaling Group."
  value       = module.asg_customized_metric_tracking.resources
}
