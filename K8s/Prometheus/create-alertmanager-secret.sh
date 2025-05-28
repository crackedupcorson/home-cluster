kubectl create secret generic alertmanager-slack-webhook \
  --from-literal=slack_api_url=$(echo $SLACK_API_URL) \
  -n monitoring