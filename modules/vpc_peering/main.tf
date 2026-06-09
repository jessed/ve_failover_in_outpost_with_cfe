# outpost -> server
resource "aws_vpc_peering_connection" "outpost_server" {
  vpc_id                    = var.outpost_id
  peer_vpc_id               = var.server_id
  auto_accept               = true
  tags = {
    Name                    = "outpost_to_server"
  }
}

resource "aws_route" "outpost_to_server" {
  route_table_id            = var.outpost_rtb
  destination_cidr_block    = var.server_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.outpost_server.id
}

resource "aws_route" "server_to_outpost" {
  route_table_id            = var.server_rtb
  destination_cidr_block    = var.outpost_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.outpost_server.id
}

## client <-> outpost
resource "aws_vpc_peering_connection" "client_outpost" {
  vpc_id                    = var.client_id
  peer_vpc_id               = var.outpost_id
  auto_accept               = true
  tags = {
    Name                    = "client_to_outpost"
  }
}

resource "aws_route" "client_to_outpost" {
  route_table_id            = var.client_rtb
  destination_cidr_block    = var.outpost_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.client_outpost.id
}

resource "aws_route" "outpost_to_client" {
  route_table_id            = var.outpost_rtb
  destination_cidr_block    = var.client_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.client_outpost.id
}

# client <-> server
resource "aws_vpc_peering_connection" "client_server" {
  vpc_id                    = var.client_id
  peer_vpc_id               = var.server_id
  auto_accept               = true
  tags = {
    Name                    = "client_to_server"
  }
}

resource "aws_route" "client_to_server" {
  route_table_id            = var.client_rtb
  destination_cidr_block    = var.server_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.client_server.id
}

resource "aws_route" "server_to_client" {
  route_table_id            = var.server_rtb
  destination_cidr_block    = var.client_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.client_server.id
}

##
## DISABLED
##

# server -> outpost
#resource "aws_vpc_peering_connection" "server_outpost" {
#  vpc_id                    = var.server_id
#  peer_vpc_id               = var.outpost_id
#  auto_accept               = true
#}


