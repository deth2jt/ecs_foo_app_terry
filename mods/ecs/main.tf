resource "aws_ecs_cluster" "ecs_cluster" {
  name = "${var.name_prefix}-cluster"

  # Optional: Enable CloudWatch Container Insights for metrics and logs
  setting {
    name  = "containerInsights"
    value = var.enable_container_insights ? "enabled" : "disabled"
  }

  tags = {

    Name        = "${var.name_prefix}" 
    Environment = var.environment
  }
}

# Attach Fargate and Fargate Spot capacity providers to the cluster
resource "aws_ecs_cluster_capacity_providers" "ecs_cluster_cap_prividers" {
  count         = length(var.default_capacity_provider_strategy)
#   for_each          = var.default_capacity_provider_strategy

  cluster_name      = aws_ecs_cluster.ecs_cluster.name

  capacity_providers = var.capacity_providers

  default_capacity_provider_strategy {
    base              = var.default_capacity_provider_strategy[count.index].base
    weight            = var.default_capacity_provider_strategy[count.index].weight
    capacity_provider = var.default_capacity_provider_strategy[count.index].capacity_provider

    # base              = each.value.base
    # weight            = each.value.weight
    # capacity_provider = each.value.capacity_provider
  }
}