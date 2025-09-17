resource "aws_ecs_cluster" "armz19372_ecs_cluster" {
  name = "armz19372_ecs_cluster"
  
  setting {
    name  = "containerInsights"
    value = "disabled"
  }
  
  tags = {
    Name = "armz19372_ecs_cluster"
  }
}

resource "aws_ecs_task_definition" "armz19372_frontend_task" {
  container_definitions = jsonencode(
    [
      {
        command      = []
        cpu          = 256
        entryPoint   = []
        environment  = [
          {
            name  = "MYSQL_DB"
            value = aws_instance.armz19372_server_private.private_dns
          }
        ]
        essential    = true
        image = "nginx"
        memory       = 512
        mountPoints  = []
        name         = "armz19372-frontend-task"
        portMappings = [
          {
            containerPort = 80
            hostPort      = 80
            protocol      = "tcp"
          }
        ]
        volumesFrom  = []
      }
    ]
  )
  execution_role_arn = data.aws_iam_role.lab_role.arn
  task_role_arn      = data.aws_iam_role.lab_role.arn

  family                   = "armz19372-frontend-task"
  requires_compatibilities = ["EC2"]

  
  placement_constraints {
    expression = "attribute:ecs.subnet-id in [${aws_subnet.armz19372_subnet_public.id}]"
    type       = "memberOf"
  }
  
  tags = {
    Name = "armz19372_frontend_task"
  }
}

resource "aws_ecs_service" "armz19372_frontend_service" {
  cluster                       = aws_ecs_cluster.armz19372_ecs_cluster.id
  deployment_maximum_percent    = 100
  deployment_minimum_healthy_percent = 0
  desired_count                 = 1
  name                         = "armz19372-frontend-service"
  task_definition              = aws_ecs_task_definition.armz19372_frontend_task.arn
  
  tags = {
    Name = "armz19372_frontend_service"
  }
}

resource "aws_ecs_task_definition" "armz19372_database_task" {
  container_definitions = jsonencode(
    [
      {
        command     = []
        cpu         = 256
        entryPoint  = []
        environment = [
          {
            name  = "MYSQL_DATABASE"
            value = "armz19372DB"
          },
          {
            name  = "MYSQL_ROOT_PASSWORD"
            value = "armz19372root"
          }
        ]
        essential   = true
        healthCheck = {
          command = [
            "mysqladmin ping -h localhost"
          ]
          interval = 30
          retries  = 10
          timeout  = 20
        }
        image       = "mysql"
        memory      = 512
        mountPoints = []
        name        = "armz19372-database"
        portMappings = [
          {
            containerPort = 3306
            hostPort      = 3306
            protocol      = "tcp"
          }
        ]
        volumesFrom = []
      }
    ]
  )


  execution_role_arn = data.aws_iam_role.lab_role.arn
  task_role_arn      = data.aws_iam_role.lab_role.arn
  family                   = "armz19372-database-task"
  requires_compatibilities = ["EC2"]

  
  placement_constraints {
    expression = "attribute:ecs.subnet-id in [${aws_subnet.armz19372_subnet_private.id}]"
    type       = "memberOf"
  }
  
  tags = {
    Name = "armz19372_database_task"
  }
}

resource "aws_ecs_service" "armz19372_database_service" {
  cluster                       = aws_ecs_cluster.armz19372_ecs_cluster.id
  deployment_maximum_percent    = 100
  deployment_minimum_healthy_percent = 0
  desired_count                 = 1
  name                         = "armz19372-database-service"
  task_definition              = aws_ecs_task_definition.armz19372_database_task.arn
  
  tags = {
    Name = "armz19372_database_service"
  }
}