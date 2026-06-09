#! /bin/bash

# This script generates the appropriate S3 authentication tokens
# to download an object from S3 storage using curl. 
# This approach is known to work as of 2024-10-25.

s3_storage_headers="s3_storage_headers.txt"
s3_bucket='jesse-att-nva'
ltm_cloud_config='bigip_conf'
full_path="$s3_bucket/$ltm_cloud_config"
iam_role='jesse_bigip_iam_role'
region='us-west-2'
metadataEndpoint="169.254.169.254/latest/meta-data/iam/security-credentials/$iam_role"

method="GET"


# Get storage access token and write storage access headers file
get_storage_auth_tokens() {
  # Get our storage access token and build authorization header
  now=$(date +'%a, %d %b %Y %H:%M:%S %z')
  access_key=$(curl -s http://$metadataEndpoint | jq -r '.AccessKeyId')
  secret_key=$(curl -s http://$metadataEndpoint | jq -r '.SecretAccessKey')
  token=$(curl -s http://$metadataEndpoint | jq -r '.Token')
}


get_storage_auth_tokens

# Either of these approaches works to create the sign_string
sign_string="GET\n\n\n${now}\nx-amz-security-token:$token\n/$full_path"
#sign_string="$(printf 'GET\\n\\n\\n%s\\nx-amz-security-token:%s\\n/%s' "$now" "$token" "$full_path")"

signature=$(echo -en "$sign_string" | openssl sha1 -hmac "$secret_key" -binary | base64)
authorization="AWS $access_key:$signature"

# Either of these options works
echo -e "Date:${now}\nx-amz-security-token:${token}\nAuthorization:${authorization}\n" > $s3_storage_headers
#printf 'Date:%s\nx-amz-security-token:%s\nAuthorization:%s\n' "$now" "$token" "$authorization" > $s3_storage_headers

curl -H "$(cat $s3_storage_headers)" "https://$s3_bucket.s3.$region.amazonaws.com/$ltm_cloud_config"


# cleanup
rm $s3_storage_headers
