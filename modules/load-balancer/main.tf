# Create LB for Endpoint Service connection point

## Create LB
resource "aws_lb" "bastion_lb" {
  name                          = var.lb.name
  load_balancer_type            = var.lb.type
  internal                      = var.lb.internal
  subnets                       = [var.subnet.id]
  ip_address_type               = var.lb.address_type
  enable_http2                  = var.lb.http2
  tags                          = var.lb.tags
}

## Create LB target-group 
resource "aws_lb_target_group" "tg" {
  for_each = var.ports
    name                        = "jessnet-nva-tg-${each.key}"
    port                        = each.key
    protocol                    = each.value
    vpc_id                      = var.vpc_id
    target_type                 = "instance"
    deregistration_delay        = 300
    proxy_protocol_v2           = var.lb.proxy_protocol_v2
    health_check {
      interval                  = 30
      port                      = 65000
      protocol                  = "TCP"
      healthy_threshold         = 3
      unhealthy_threshold       = 3
    }
    tags = {
      Name      = "jessnet-nva-tg-${each.key}"
    }
}

resource "aws_autoscaling_attachment" "asg" {
  for_each = var.ports
    autoscaling_group_name      = var.asg.id
    lb_target_group_arn         = aws_lb_target_group.tg[each.key].arn
}

#resource "aws_lb_target_group_attachment" "tga" {
#  for_each = var.ports
#    target_group_arn            = aws_lb_target_group.tg[each.key].arn
#    port                        = each.key
#    target_id                   = var.target.arn
#}

## Create LB rule

## Create LB listener
resource "aws_lb_listener" "listener" {
  load_balancer_arn             = aws_lb.bastion_lb.arn
  for_each = var.ports
    port                        = each.key
    protocol                    = each.value
    default_action {
      target_group_arn          = aws_lb_target_group.tg[each.key].arn
      type                      = "forward"
    }
}

