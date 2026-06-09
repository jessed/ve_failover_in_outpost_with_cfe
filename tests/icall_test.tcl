#! /bin/tclsh

# This iCall script downloads external data-group files from aws and 
# updates the system data-groups from them.

set DEBUG 1


set DGUrlLinkToDstPort "s3://testingbucketsep2024/datagroup/binary/LinkIdToDstPort.txt"

exec /shared/awscli/bin/aws s3 cp $DGUrlLinkToDstPort /var/tmp/DGUrlLinkToDstPort
exec tmsh modify sys file data-group /common/linkIdToDstPort separator ":=" source-path file:/var/tmp/DGUrlLinkToDstPort type string

