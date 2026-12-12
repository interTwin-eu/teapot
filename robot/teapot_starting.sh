#!/bin/bash
until curl --head -fsS https://keycloak:9000/health/ready; do
  echo "Waiting for Keycloak..."
  sleep 2
done

eval "$(oidc-agent)"
echo "" > pw-file
oidc-gen --flow password -f /tmp/test_client_config_final.json --op-username test-user1 --op-password secret1  --prompt none --pw-file pw-file test-user1
rm pw-file

response=$(curl -H "Authorization: Bearer $(oidc-token test-user1)" http://alise:8000/api/v1/target/keycloak_test/get_apikey)
apikey=$(echo "${response}" | jq -r '.apikey')
sed -i "s/^APIKEY =.*/APIKEY = ${apikey}/" /etc/teapot/config.ini

sed -i "s/^mapping = .*/mapping = ${TEAPOT_MODE}/" /etc/teapot/config.ini

if [ "${TEAPOT_OFFLINE_VERIFICATION:-false}" = "true" ]; then
  sed -i "s/^# offline_verification = true/offline_verification = true/" /etc/teapot/config.ini
fi

if [ -n "${TEAPOT_REQUIRED_ENTITLEMENTS:-}" ]; then
  sed -i "s|^# required_entitlements = .*|required_entitlements = ${TEAPOT_REQUIRED_ENTITLEMENTS}|" /etc/teapot/config.ini
fi

exec python3 teapot.py