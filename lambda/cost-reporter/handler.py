import json
import boto3
import os
from datetime import datetime, timedelta

ce = boto3.client('ce')
sns = boto3.client('sns')

SNS_TOPIC_ARN = os.environ['SNS_TOPIC_ARN']
ALERT_THRESHOLD = float(os.environ.get('ALERT_THRESHOLD', '10.0'))

def lambda_handler(event, context):
    end = datetime.utcnow().date()
    start = end - timedelta(days=30)

    response = ce.get_cost_and_usage(
        TimePeriod={
            'Start': start.strftime('%Y-%m-%d'),
            'End':   end.strftime('%Y-%m-%d')
        },
        Granularity='DAILY',
        Metrics=['UnblendedCost'],
        GroupBy=[{'Type': 'DIMENSION', 'Key': 'SERVICE'}]
    )

    total = 0.0
    daily_costs = []

    for result in response['ResultsByTime']:
        day_total = sum(
            float(g['Metrics']['UnblendedCost']['Amount'])
            for g in result['Groups']
        )
        total += day_total
        daily_costs.append({
            'date': result['TimePeriod']['Start'],
            'cost': round(day_total, 4)
        })

    report = {
        'period': f"{start} to {end}",
        'total_usd': round(total, 4),
        'daily_costs': daily_costs,
        'generated_at': datetime.utcnow().isoformat()
    }

    print(json.dumps(report))

    if total > ALERT_THRESHOLD:
        sns.publish(
            TopicArn=SNS_TOPIC_ARN,
            Subject=f"FinOps Alert: ${total:.2f} spend in last 30 days",
            Message=json.dumps(report, indent=2)
        )
        print(f"Alert sent - total ${total:.2f} exceeded threshold ${ALERT_THRESHOLD}")

    return {'statusCode': 200, 'total_usd': report['total_usd']}
