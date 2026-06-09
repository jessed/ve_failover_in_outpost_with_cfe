#! /usr/bin/bash

addr="10.200.10.21"

aws_role="jesse_bigip_iam_role"
#metaDataEndPoint="169.254.169.254/latest/meta-data/iam/security-credentials/$aws_role"
metaDataEndPoint="169.254.169.254/latest/meta-data"

#access_key=$(curl -s http://$metaDataEndPoint/iam/security-credentials/$aws_role | jq -r '.AccessKeyId')
#secret_key=$(curl -s http://$metaDataEndPoint/iam/security-credentials/$aws_role | jq -r '.SecretAccessKey')
#token=$(curl -s http://$metaDataEndPoint/iam/security-credentials/$aws_role | jq -r '.Token')

dataNicMac=$(tmsh show net interface 1.1 all-properties | awk '/1\.1/ { print $3 }')
eniId=$(curl -s http://${metaDataEndPoint}/network/interfaces/macs/$dataNicMac/interface-id)


echo "access_key: $access_key"
echo "secret_key: $secret_key"
echo "token:      $token"

