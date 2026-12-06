import boto3

# Region tempat instance berada (N. Virginia)
region = 'us-east-1'
# ID instance1 diganti placeholder di repo ini
instances = ['<INSTANCE_ID_INSTANCE1>']

ec2 = boto3.client('ec2', region_name=region)


def lambda_handler(event, context):
    # Menghentikan instance yang terdaftar setiap kali fungsi dipanggil
    ec2.stop_instances(InstanceIds=instances)
    print('stopped your instances: ' + str(instances))
