#!/bin/bash
# Script cài đặt và khởi động ứng dụng Flask

# 1. Cài đặt Python và thư viện
yum update -y
yum install -y python3 python3-pip git

# 2. Tạo môi trường ảo và cài đặt thư viện
mkdir -p /app
cd /app
python3 -m venv venv
source venv/bin/activate
pip install Flask boto3 PyMySQL

# 3. THIẾT LẬP CÁC BIẾN MÔI TRƯỜNG từ Terraform Template
export DB_ENDPOINT="${db_endpoint}"
export DB_USER="${db_user}"
export DB_PASSWORD="${db_password}"
export DB_NAME="${db_name}"
export S3_BUCKET="${s3_bucket_name}"
export WEB_PORT="${web_port}"

# 4. Ghi nội dung ứng dụng Python vào /app/app.py
# Nội dung của tệp Python riêng biệt được truyền qua biến 'app_code' của template
cat <<EOF > /app/app.py
${app_code}
EOF

# 5. Chạy ứng dụng Flask trên nền (background)
# Đảm bảo lệnh python3 sử dụng môi trường ảo đã được activate
nohup /app/venv/bin/python3 /app/app.py > /var/log/flask_app.log 2>&1 &