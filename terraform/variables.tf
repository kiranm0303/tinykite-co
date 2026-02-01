variable "aws_region" {
  type        = string
  description = "AWS region for resources"
  default     = "eu-west-2"
}

variable "ecr_repo_name" {
  type        = string
  description = "ECR repository name"
  default     = "tinykite-backend"
}

variable "project_name" {
  type        = string
  description = "Project name prefix for resources"
  default     = "tinykite"
}

variable "environment" {
  type        = string
  description = "Environment name"
  default     = "dev"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "Public subnet CIDR blocks (at least 2 for ALB)"
  default     = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "Private subnet CIDR blocks (at least 2 for ECS tasks)"
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "container_port" {
  type        = number
  description = "Container port exposed by the app"
  default     = 8000
}

variable "health_check_path" {
  type        = string
  description = "HTTP path used for target group health checks"
  default     = "/health"
}

variable "task_cpu" {
  type        = string
  description = "Fargate task CPU units (e.g., 256, 512, 1024)"
  default     = "512"
}

variable "task_memory" {
  type        = string
  description = "Fargate task memory in MiB (e.g., 512, 1024, 2048)"
  default     = "1024"
}

variable "desired_count" {
  type        = number
  description = "Number of ECS tasks to run"
  default     = 1
}

variable "image_tag" {
  type        = string
  description = "ECR image tag to deploy"
  default     = "latest"
}

variable "log_retention_days" {
  type        = number
  description = "CloudWatch log retention in days"
  default     = 7
}

variable "github_owner" {
  type        = string
  description = "GitHub organization or user name"
  default     = "kiranm0303"
}

variable "github_repo" {
  type        = string
  description = "GitHub repository name"
  default     = "tinykite-co"
}

variable "github_branch" {
  type        = string
  description = "GitHub branch allowed to assume the role"
  default     = "kiran/infra-code"
}
