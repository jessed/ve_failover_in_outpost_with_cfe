output "ep_interface"       { value = aws_vpc_endpoint.bastion.network_interface_ids }
output "ep_name"            { value = aws_vpc_endpoint.bastion.dns_entry }
output "ep_id"              { value = aws_vpc_endpoint.bastion.id }
