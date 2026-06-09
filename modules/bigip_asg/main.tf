# Create BIG-IP(s)

## launch template
resource "aws_launch_template" "bastion_bigips" {
  name_prefix                   = var.bigip.prefix
  image_id                      = var.bigip.ami
  instance_type                 = var.bigip.instance_type
  key_name                      = var.aws_f5_key
  user_data                     = base64gzip(local_file.ltm_cloud_init.content)

  instance_initiated_shutdown_behavior = "terminate"

  iam_instance_profile {
    name                        = var.instance_profile.name
  }

  tags = {
    Name                        = var.bigip.prefix
    service                     = "nva"
  }

  # Mgmt interface
  network_interfaces {
    subnet_id                   = var.mgmt_subnet.id
    associate_public_ip_address = true
    delete_on_termination       = true
    security_groups             = [var.mgmt_sg_id, var.data_sg_id]
  }

  # Data interface
  # NOTE: AWS does not permit ASG instances to have interfaces on different networks
  #       and BIG-IP does not allow a data-plane IP address to overlap with the 
  #       management IP, so BIG-IP cannot be run with multiple interfaces while 
  #       part of an ASG.
  #network_interfaces {
  #  subnet_id                   = var.data_subnet.id
  #  device_index                = 1
  #  delete_on_termination       = true
  #  security_groups             = [var.data_sg_id]
  #}
}

## auto-scaling group
resource "aws_autoscaling_group" "bastion_asg" {
  name                          = var.bigip.asg_name
  vpc_zone_identifier           = [var.mgmt_subnet.id]
  min_size                      = var.bigip.asg_min
  max_size                      = var.bigip.asg_max
  force_delete                  = true
  health_check_grace_period     = var.bigip.monitor_grace_period

  lifecycle {
    create_before_destroy       = true
    ignore_changes              = [load_balancers, target_group_arns]
  }

  launch_template {
    id                          = aws_launch_template.bastion_bigips.id
    version                     = "$Latest"
  }

  tag {
    key                         = "Name"
    value                       = var.bigip.asg_name
    propagate_at_launch         = true
  }
}

#resource "aws_autoscaling_attachment" "asg_attach" {
#  autoscaling_group_name        = aws_autoscaling_group.bastion_asg.id
#  lb_target_group_arn           = var.target_group.arn
#}

