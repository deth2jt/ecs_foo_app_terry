resource "aws_ecs_task_definition" "ecs_svc" {
  family                   = var.family
  requires_compatibilities = var.default_capacity_provider_strategy[*].capacity_provider
  network_mode             = "awsvpc"
  cpu                      = var.cpu
  memory                   = var.memory
  execution_role_arn       = var.execution_role_arn 
  task_role_arn            = var.task_role_arn

  container_definitions = jsonencode([
    {
      name      = var.container_name
      image     = var.container_image
      essential = true

      portMappings = [
        {
          containerPort = var.port
          hostPort      = var.port
          protocol      = "tcp"
        }
      ]

      environment = [
        {
          name  = "APP_ENV"
          value = var.environment
        }
      ]
      #TODO
      health_check = {
        command     = []
        interval    = 30
        timeout     = 5
        retries     = 3
        startPeroid = 60
      }

    #   secrets = [
    #     {
    #       name      = "DB_PASSWORD"
    #       valueFrom = var.db_password_secret_arn
    #     }
    #   ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/${var.family}"
          "awslogs-region"        = var.region
          "awslogs-stream-prefix" = "ecs"
        }
      }
    }
  ])
}