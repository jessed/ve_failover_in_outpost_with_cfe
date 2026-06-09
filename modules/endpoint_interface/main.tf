# Create endpoint interface
resource "aws_vpc_endpoint" "bastion" {
  vpc_id                      = var.vpc_id
  service_name                = var.service_name
  vpc_endpoint_type           = "Interface"
  auto_accept                 = true
  private_dns_enabled         = true

  security_group_ids          = [ var.security_group_id ]
  subnet_ids                  = [ var.subnet.id ]

  tags = {
    Name                      = "${var.name}.endpoint"
  }
}
