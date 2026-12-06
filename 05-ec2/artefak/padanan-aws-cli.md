# Padanan AWS CLI (referensi, tidak dijalankan di lab)

Di lab ini semua langkah dikerjakan lewat console. Perintah di bawah hanya padanannya sebagai bahan belajar. Nilai dalam `<...>` adalah placeholder.

```bash
# Launch instance + termination protection + user data (Task 1)
aws ec2 run-instances \
  --image-id <ami-al2023> --instance-type t2.micro --key-name vockey \
  --subnet-id <subnet-publicsubnet1> --security-group-ids <sg-id> \
  --disable-api-termination --user-data file://user-data.sh \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=Web Server}]'

# Buka port 80 (Task 3)
aws ec2 authorize-security-group-ingress \
  --group-id <sg-id> --protocol tcp --port 80 --cidr 0.0.0.0/0

# Stop, ganti tipe, aktifkan stop protection (Task 4)
aws ec2 stop-instances --instance-ids <instance-id>
aws ec2 modify-instance-attribute --instance-id <instance-id> --instance-type "{\"Value\": \"t2.small\"}"
aws ec2 modify-instance-attribute --instance-id <instance-id> --disable-api-stop

# Perbesar volume (Task 4)
aws ec2 modify-volume --volume-id <volume-id> --size 10

# Start lagi
aws ec2 start-instances --instance-ids <instance-id>

# Matikan stop protection lalu stop (Task 6)
aws ec2 modify-instance-attribute --instance-id <instance-id> --no-disable-api-stop
aws ec2 stop-instances --instance-ids <instance-id>
```
