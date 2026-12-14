output "vpc_id" {
  type = string
  value = aws_vpc.ecs_vpc.id
}
output "public_subnet_ids" {
  type = set(string)
  value = aws_subnet.ecs_public[*].id
}


output "private_subnet_ids" {
  type = set(string)
  value = aws_subnet.ecs_private[*].id
}