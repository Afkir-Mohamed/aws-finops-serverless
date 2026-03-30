import json
import boto3
import os

sns = boto3.client('sns')
SNS_TOPIC_ARN = os.environ['SNS_TOPIC_ARN']

def lambda_handler(event, context):
    print(json.dumps(event))

    for record in event.get('Records', []):
        body = json.loads(record['body'])
        message = json.loads(body.get('Message', '{}'))

        alert = {
            'type': 'cost_anomaly',
            'details': message,
            'received_at': __import__('datetime').datetime.utcnow().isoformat()
        }

        sns.publish(
            TopicArn=SNS_TOPIC_ARN,
            Subject="FinOps Anomaly Detected",
            Message=json.dumps(alert, indent=2)
        )
        print(f"Anomaly alert forwarded: {json.dumps(alert)}")

    return {'statusCode': 200}
