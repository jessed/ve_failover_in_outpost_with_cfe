# Create AWS host (client/server)

resource "aws_network_interface" "data_nic" {
  count                       = var.hosts.count
  subnet_id                   = var.data_subnet_id
  security_groups             = var.sg_id
  source_dest_check           = false
  private_ips                 = [ cidrhost(var.data_cidr, count.index+101) ]

  attachment {
    instance                  = aws_instance.hosts.*.id[count.index]
    device_index              = 1
  }

  tags = {
    owner                     = var.f5_common.owner
    Name                      = format("%s%02d-data_nic", var.hosts.host_prefix, count.index+1)
  }
}

resource "aws_instance" "hosts" {
  count                       = var.hosts.count
  key_name                    = var.f5_common.key
  ami                         = var.hosts.ami
  instance_type               = var.hosts.instance_type
  subnet_id                   = var.mgmt_subnet_id
  availability_zone           = var.f5_common.zone
  associate_public_ip_address = true
  security_groups             = var.sg_id
  user_data_base64            = base64gzip(local_file.host_init[count.index].content)

  iam_instance_profile        = var.instance_profile.name

  tags = {
    Name                      = format("%s%02d", var.hosts.host_prefix, count.index+1)
    hostname                  = format("%s%02d.%s", var.hosts.host_prefix, count.index+1, var.hosts.domain)
    owner                     = var.f5_common.owner
  }

  # Update local hosts file
  provisioner "local-exec" {
    command                   = "${path.root}/scripts/update_hosts.bash ${self.tags.Name} ${self.public_ip}"
  }
}

# cloud-init script
resource "local_file" "host_init" {
  count                       = var.hosts.count
  content = templatefile("${path.root}/templates/linux_cloud_init.bash.template", {
    work_dir                  = var.hosts.work_dir
    log_file                  = var.hosts.log_file
    user_name                 = var.hosts.user_name
    data_ip                   = cidrhost(var.data_cidr, count.index+101)
    test_script               = ""
    #test_script               = base64encode(local_file.nva_tests.content)
    nginx_cfg                 = base64encode("${path.root}/templates/${var.hosts.nginx_cfg}")
  })
  filename                    = "${path.root}/work_tmp/cloud_init_client${count.index}.bash"
}

# NVA tests script
#resource "local_file" "nva_tests" {
#  content = templatefile("${path.root}/templates/nva_tests.bash.template", {
#    ple_ip                    = var.ep_name[0].dns_name
#  })
#  filename                    = "${path.root}/work_tmp/nva_tests.bash"
#}


