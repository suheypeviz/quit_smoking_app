import os
import logging
import clamd
from flask import Flask, request
from minio import Minio

app = Flask(__name__)
logging.basicConfig(level=logging.INFO)

# Config
MINIO_ENDPOINT = os.getenv("MINIO_ENDPOINT", "minio:9000")
ACCESS_KEY = os.getenv("MINIO_ACCESS_KEY", "minioadmin")
SECRET_KEY = os.getenv("MINIO_SECRET_KEY", "minioadmin")
CLAMAV_HOST = os.getenv("CLAMAV_HOST", "clamav")

# Initialize Clients
minio_client = Minio(
    MINIO_ENDPOINT,
    access_key=ACCESS_KEY,
    secret_key=SECRET_KEY,
    secure=False
)
cd = clamd.ClamdNetworkSocket(host=CLAMAV_HOST, port=3310)

@app.route('/webhook', methods=['POST'])
def webhook():
    data = request.json
    # MinIO sends events in a specific JSON structure
    if not data or 'EventName' not in data:
        # Check standard S3 event structure
        if 'Records' not in data:
            return "Ignored", 200
            
    for record in data['Records']:
        bucket_name = record['s3']['bucket']['name']
        object_name = record['s3']['object']['key']
        
        logging.info(f"Scanning: {bucket_name}/{object_name}")

        try:
            # 1. Get object as a stream
            response = minio_client.get_object(bucket_name, object_name)
            
            # 2. Stream directly to ClamAV (no local file save needed)
            scan_result = cd.instream(response)
            
            response.close()
            
            # 3. Check result
            if scan_result and scan_result['stream'][0] == 'FOUND':
                virus_name = scan_result['stream'][1]
                logging.warning(f"⚠️ VIRUS DETECTED: {virus_name} in {object_name}")
                
                # ACTION: Delete the file immediately
                minio_client.remove_object(bucket_name, object_name)
                logging.info(f"Using Action: DELETED infected file {object_name}")
            else:
                logging.info(f"✅ Clean: {object_name}")

        except Exception as e:
            logging.error(f"Error scanning {object_name}: {e}")

    return "OK", 200

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000)