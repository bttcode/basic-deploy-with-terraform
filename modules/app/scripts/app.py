# modules/app/scripts/app.py

from flask import Flask, request, render_template_string
import boto3
import pymysql.cursors
import os
import sys

app = Flask(__name__)

# --- LẤY CẤU HÌNH TỪ BIẾN MÔI TRƯỜNG ---
DB_HOST = os.environ.get("DB_ENDPOINT")
DB_USER = os.environ.get("DB_USER")
DB_PASSWORD = os.environ.get("DB_PASSWORD")
DB_NAME = os.environ.get("DB_NAME")
S3_BUCKET = os.environ.get("S3_BUCKET")
WEB_PORT = int(os.environ.get("WEB_PORT", 8080)) 

# --- Hàm kết nối Database ---
def get_db_connection():
    if not all([DB_HOST, DB_USER, DB_PASSWORD, DB_NAME]):
        raise Exception("Missing database environment variables.")
        
    return pymysql.connect(host=DB_HOST,
                           user=DB_USER,
                           password=DB_PASSWORD,
                           database=DB_NAME,
                           cursorclass=pymysql.cursors.DictCursor)

# --- Khởi tạo Bảng Database ---
def init_db():
    try:
        conn = get_db_connection()
        with conn.cursor() as cursor:
            # Tạo bảng nếu chưa tồn tại
            cursor.execute("CREATE TABLE IF NOT EXISTS users (id INT AUTO_INCREMENT PRIMARY KEY, username VARCHAR(50), created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)")
        conn.commit()
    except Exception as e:
        print(f"Database Initialization Error: {e}", file=sys.stderr)
        # Bỏ qua lỗi DB trong init để ứng dụng vẫn có thể chạy
    finally:
        if 'conn' in locals() and conn.open:
            conn.close()

# --- Định nghĩa Routes (Các trang Web) ---
@app.route('/', methods=['GET', 'POST'])
def index():
    init_db() 
    message = ""
    
    # Xử lý POST (Tạo User Record)
    if request.method == 'POST':
        # ... (logic xử lý POST và kết nối DB vẫn giữ nguyên) ...
        username = request.form.get('username')
        if username:
            try:
                conn = get_db_connection()
                with conn.cursor() as cursor:
                    sql = "INSERT INTO users (username) VALUES (%s)"
                    cursor.execute(sql, (username,))
                conn.commit()
                message = f"User '{username}' recorded successfully!"
            except Exception as e:
                message = f"DB Error: {str(e)}"
            finally:
                if 'conn' in locals() and conn.open:
                    conn.close()

    # Lấy danh sách Users từ DB
    users = []
    try:
        conn = get_db_connection()
        with conn.cursor() as cursor:
            cursor.execute("SELECT id, username, created_at FROM users ORDER BY created_at DESC")
            users = cursor.fetchall()
    except Exception as e:
        message = f"DB Listing Error: {str(e)}"
    finally:
        if 'conn' in locals() and conn.open:
            conn.close()

    # Template HTML
    return render_template_string("""
        <!DOCTYPE html>
        <html>
        <head><title>Python Flask 3-Tier App</title></head>
        <body>
          <h1>Python Flask Web App</h1>
          <p>Server running on private IP: {{ request.host.split(':')[0] }}</p>
          <hr>
                                  
          <h2>User Registration</h2>
          {% if message %}<p style='color: green;'>{{ message }}</p>{% endif %}
          <form method="POST">
            <label for="username">Username:</label><br>
            <input type="text" id="username" name="username" required><br><br>
            <input type="submit" value="Create Record">
          </form>

          <h2>Existing Users:</h2>
          <ul>
            {% for user in users %}
              <li>ID: {{ user.id }} - Name: {{ user.username }} ({{ user.created_at }})</li>
            {% endfor %}
          </ul>
        </body>
        </html>
    """, message=message, users=users)

if __name__ == '__main__':
    print(f"Starting Flask app on port {WEB_PORT}...")
    app.run(host='0.0.0.0', port=WEB_PORT)