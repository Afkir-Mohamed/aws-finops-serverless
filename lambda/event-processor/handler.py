import json
import boto3
import os
from datetime import datetime

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table(os.environ['DYNAMODB_TABLE'])

def lambda_handler(event, context):
    print(f"Received {len(event['Records'])} records")

    for record in event['Records']:
        body = json.loads(record['body'])
        message = json.loads(body.get('Message', body))

        item = {
            'id': record['messageId'],
            'timestamp': datetime.utcnow().isoformat(),
            'source': message.get('source', 'unknown'),
            'payload': json.dumps(message),
            'status': 'processed'
        }

        table.put_item(Item=item)
        print(f"Stored item: {item['id']}")

    return {'statusCode': 200, 'processed': len(event['Records'])}
