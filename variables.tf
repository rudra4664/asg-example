variable "region" {
  description = "AWS region to deploy the example resources into."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Base name used to tag and identify the example resources."
  type        = string
  default     = "tf-aws-asg-example"
}

variable "ami_id" {
  description = "AMI id used by the example launch templates. Replace with a real AMI id for your region."
  type        = string
  default     = "ami-0123456789abcdef0"
}

variable "key_name" {
  description = "Name of an existing EC2 key pair. Replace with a real key pair name before applying."
  type        = string
  default     = "example-keypair"
}

variable "subnet_ids" {
  description = "Subnet ids the Auto Scaling Groups launch instances into. Replace with real subnet ids."
  type        = list(string)
  default     = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
}

variable "security_group_ids" {
  description = "Security group ids attached to the example launch templates. Replace with real security group ids."
  type        = list(string)
  default     = ["sg-0123456789abcdef0"]
}

variable "iam_instance_profile_name" {
  description = "Name of an existing IAM instance profile. Replace with a real instance profile name."
  type        = string
  default     = "example-instance-profile"
}

variable "target_group_arn" {
  description = "ARN of an existing ELB/ALB target group. Replace with a real target group ARN."
  type        = string
  default     = "arn:aws:elasticloadbalancing:us-east-1:123456789012:targetgroup/example-tg/0123456789abcdef"
}

variable "vpc_lattice_target_group_arn" {
  description = "ARN of an existing VPC Lattice target group. Replace with a real target group ARN."
  type        = string
  default     = "arn:aws:vpc-lattice:us-east-1:123456789012:targetgroup/tg-0123456789abcdef0"
}

variable "sns_topic_arn" {
  description = "ARN of an existing SNS topic used for Auto Scaling notifications. Replace with a real topic ARN."
  type        = string
  default     = "arn:aws:sns:us-east-1:123456789012:example-asg-notifications"
}

variable "lifecycle_hook_role_arn" {
  description = "ARN of an existing IAM role Auto Scaling assumes to publish lifecycle hook notifications. Replace with a real role ARN."
  type        = string
  default     = "arn:aws:iam::123456789012:role/example-asg-lifecycle-hook-role"
}

variable "lifecycle_hook_notification_target_arn" {
  description = "ARN of the SQS queue or SNS topic that receives lifecycle hook notifications. Replace with a real target ARN."
  type        = string
  default     = "arn:aws:sns:us-east-1:123456789012:example-asg-lifecycle-notifications"
}

variable "license_configuration_arn" {
  description = "ARN of an existing AWS License Manager configuration. Replace with a real license configuration ARN."
  type        = string
  default     = "arn:aws:license-manager:us-east-1:123456789012:license-configuration:lic-0123456789abcdef0123456789abcdef"
}
