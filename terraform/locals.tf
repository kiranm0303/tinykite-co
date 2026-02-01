locals {
  name = "${var.project_name}-backend"
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
  }
}
