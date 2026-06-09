secgroups = {
  mgmt = {
    name            = "jessnet-mgmt_sg"
    allowed_cidr    = [ "67.160.68.207/32",
                        "204.107.19.0/24",
                        "10.200.0.0/16",
                        "10.210.0.0/16",
                        "10.220.0.0/16"
                      ]
    ports = {
      "22"          = "TCP"
      "80"          = "TCP"
      "443"         = "TCP"
      "8443"        = "TCP"
      "161"         = "UDP"
    }
  }
  data = {
    name            = "jessnet-data_ports"
    allowed_cidr    = [ "10.200.0.0/16", "10.210.0.0/16", "10.220.0.0/16" ]
    ports = {
      "80"          = "TCP"
      "443"         = "TCP"
      "5901"        = "TCP"
      "5902"        = "TCP"
      "6300"        = "TCP"
      "4025"        = "TCP"
      "5025"        = "TCP"
      "6025"        = "TCP"
      "7025"        = "TCP"
      "8025"        = "TCP"
    }
  }

#  server = {
#    name            = "jessnet-server_sg"
#    allowed_cidr    = [ "10.200.0.0/16", "10.210.0.0/16", "10.220.0.0/16" ]
#    ports = {
#      "0"           = "-1"
#    }
#  }
}

