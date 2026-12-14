locals {
  # Flatten the nested list so every (port + cidr) pair gets its own unique key
  flattened_ingress_rules = flatten([
    for rule in var.ingress_rules : [
      for cidr in rule.cidr_blocks : {
        key         = "${rule.protocol}-${rule.from_port}-${rule.to_port}-${cidr}"
        from_port   = rule.from_port
        to_port     = rule.to_port
        protocol    = rule.protocol
        cidr_ipv4   = cidr
      }
    ]
  ])
  flattened_egress_rules = flatten([
    for rule in var.egress_rules : [
      for cidr in rule.cidr_blocks : {
        key         = "${rule.protocol}-${rule.from_port}-${rule.to_port}-${cidr}"
        from_port   = rule.from_port
        to_port     = rule.to_port
        protocol    = rule.protocol
        cidr_ipv4   = cidr
      }
    ]
  ])
}

resource "aws_security_group" "ecs_sg" {
  name   = "${var.name}-ecs-sg"

  vpc_id = var.vpc_id

#   dynamic "ingress" {
#     for_each = var.ingress_rules
#     content {
#         from_port 
#     }
#   }
  tags = {
    Name        = "${var.name}-ecs-sg" 
    # Environment = var.environment
  }
}



resource "aws_vpc_security_group_ingress_rule" "distinct_ports" {
#   for_each                     = var.ingress_rules
  count                        = length(local.flattened_ingress_rules)

  security_group_id            = aws_security_group.ecs_sg.id
#   referenced_security_group_id = var.ingress_rules[count.index].security_groups.id
  from_port                    = local.flattened_ingress_rules[count.index].from_port
  to_port                      = local.flattened_ingress_rules[count.index].to_port
  ip_protocol                  = try(local.flattened_ingress_rules[count.index].protocol, "tcp")
  cidr_ipv4                    = try(local.flattened_ingress_rules[count.index].cidr_ipv4, null)
  description                  = "Allow ${local.flattened_ingress_rules[count.index].key }"
  
}

resource "aws_vpc_security_group_egress_rule" "distinct_ports" {
#   for_each                     = var.egress_rules
  count                        = length(local.flattened_egress_rules)

  security_group_id            = aws_security_group.ecs_sg.id
  from_port                    = local.flattened_egress_rules[count.index].from_port
  to_port                      = local.flattened_egress_rules[count.index].to_port
  ip_protocol                  = try(local.flattened_egress_rules[count.index].protocol, "tcp")
  cidr_ipv4                    = try(local.flattened_egress_rules[count.index].cidr_ipv4, null)
  description                  = "Allow ${local.flattened_egress_rules[count.index].key}"
}