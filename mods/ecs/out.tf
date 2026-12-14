output "cluster_id" {
    description = "value"
    value       = "aws_ecs_cluster.ecs_cluster.id" 
}

output "default_capacity_provider_strategy" {
  description = ""
#   type = set(string)
  value = var.default_capacity_provider_strategy
}