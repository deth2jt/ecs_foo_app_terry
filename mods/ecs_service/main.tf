resource "aws_ecs_service" "foo_svc" {
  name                              = "${var.name_prefix}-ecs_service"
  cluster                           = var.ecs_cluster_id
  task_definition                   = var.task_definition_arn
  desired_count                     = var.desired_count
  launch_type                       = var.launch_type
  force_new_deployment              = var.force_new_deployment
  health_check_grace_period_seconds = var.health_check_grace_period_seconds


    network_configuration {
        subnets          = var.private_subnet_ids
        security_groups  = var.security_groups_id
        assign_public_ip = false
    }


    load_balancer {
        target_group_arn = var.target_group_arn
        container_name   = var.container_name
        container_port   = var.container_port
    }

    deployment_circuit_breaker {
        enable   = true
        rollback = true
    }

    deployment_controller {
      type = "ECS"
    }

    lifecycle {
        ignore_changes = [desired_count]
    }

    tags = {
        Name = "${var.name_prefix}-ecs_service"
        Environment = var.environment
    }

}