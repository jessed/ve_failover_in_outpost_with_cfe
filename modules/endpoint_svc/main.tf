
# Create endpoint service
resource "aws_vpc_endpoint_service" "nva_ep" {
  acceptance_required               = var.ep_svc.require_acceptance
  network_load_balancer_arns        = [ var.lb_arn ]
  tags = {
    Name                            = var.ep_svc.name
  }
}
