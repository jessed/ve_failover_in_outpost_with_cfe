resource "aws_security_group" "default" {
  name                        = var.sg.name
  vpc_id                      = var.vpc_id

  tags = {
    Name                      = var.sg.name
  }
}

resource "aws_security_group_rule" "ingress" {
  type                        = "ingress"
  security_group_id           = aws_security_group.default.id
  from_port                   = 0
  to_port                     = 0
  protocol                    = "-1"
  self                        = true
}
