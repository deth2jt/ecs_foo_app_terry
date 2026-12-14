resource "aws_iam_role" "ecs_execution_role" {
  name               = "${var.name_prefix}-ecs-execution-role"


  assume_role_policy = jsonencode({
        Version         = "2012-10-17",
        Statement       = [{
            Effect      = "Allow",
            Action      = "sts:AssumeRole",
            Principle   = {
                
                Service = "ecs-tasks.amazonaws.com"
            }
        }]
    }
  )


  tags = {
    Name        = "${var.name_prefix}-ecs-execution-role" 
    # Environment = var.environment
  }
}

resource "aws_iam_role_policy_attachment" "ecs_execution_policy" {
  role          = aws_iam_role.ecs_execution_role.name
  policy_arn    = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role_policy_attachment" "log_policy" {
  count         = var.attach_cloudwatch_policy ? 1 : 0 
  role          = aws_iam_role.ecs_execution_role.name
  policy_arn    = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
}

resource "aws_iam_role_policy_attachment" "ssm_policy" {
  count         = var.attach_ssm_policy ? 1 : 0 
  role          = aws_iam_role.ecs_execution_role.name
  policy_arn    = "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess"
}



resource "aws_iam_role" "ecs_task_role" {
  name               = "${var.name_prefix}-ecs-task-role"


  assume_role_policy = jsonencode({
        Version         = "2012-10-17",
        Statement       = [{
            Effect      = "Allow",
            Action      = "sts:AssumeRole",
            Principle   = {
                Service = "ecs-tasks.amazonaws.com"
            }

        }]
    }
  )


  tags = {
    Name        = "${var.name_prefix}-ecs-task-role" 
    # Environment = var.environment
  }
}



resource "aws_iam_role_policy" "custom_task_access" {
  count         = var.create_custom_task_policy ? 1 : 0  
  name          = "${var.name_prefix}-ecs-task-policy"
  role          = aws_iam_role.ecs_task_role.name
  policy        = var.custom_task_policy_json
}


resource "aws_iam_role_policy" "custom_execution_access" {
  count         = var.create_custom_execution_policy ? 1 : 0  
  name          = "${var.name_prefix}-ecs-execution-policy"
  role          = aws_iam_role.ecs_task_role.name
  policy        = var.custom_execution_policy_json
}

resource "aws_iam_role_policy" "custom_registry_deploy_policy" {
  name          = "${var.name_prefix}-ecs-registry-deploy-policy"
  role          =  aws_iam_role.ecs_task_role.name
  policy        = var.custom_git_reg_access_json
}
