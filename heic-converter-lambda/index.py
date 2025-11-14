"""
AWS Lambda function to convert HEIC/HEIF images to JPEG format.
Uses pillow-heif library for HEIC support.

Deploy this as a Lambda function with a Function URL or API Gateway.
"""

import json
import base64
import io
from PIL import Image
import pillow_heif

# Register HEIF opener with PIL
pillow_heif.register_heif_opener()


def lambda_handler(event, context):
    """
    Convert HEIC/HEIF image to JPEG format.

    Expected input:
    - Body contains base64-encoded HEIC image
    - Or multipart form data with 'file' field

    Returns:
    - Base64-encoded JPEG image with 200 status
    - Error message with 400/500 status on failure
    """

    try:
        # Parse input
        if 'body' in event:
            # Handle base64-encoded body
            if event.get('isBase64Encoded', False):
                image_data = base64.b64decode(event['body'])
            else:
                # Try to parse as JSON
                try:
                    body = json.loads(event['body'])
                    image_data = base64.b64decode(body.get('file', ''))
                except json.JSONDecodeError:
                    # Assume raw binary data
                    image_data = event['body'].encode() if isinstance(event['body'], str) else event['body']
        else:
            return {
                'statusCode': 400,
                'body': json.dumps({'error': 'No image data provided'})
            }

        # Open HEIC image
        image = Image.open(io.BytesIO(image_data))

        # Convert to RGB (JPEG doesn't support transparency)
        if image.mode in ('RGBA', 'LA', 'P'):
            # Create white background
            background = Image.new('RGB', image.size, (255, 255, 255))
            if image.mode == 'P':
                image = image.convert('RGBA')
            background.paste(image, mask=image.split()[-1] if image.mode in ('RGBA', 'LA') else None)
            image = background
        elif image.mode != 'RGB':
            image = image.convert('RGB')

        # Save as JPEG
        output_buffer = io.BytesIO()
        image.save(output_buffer, format='JPEG', quality=95, optimize=True)
        output_buffer.seek(0)

        # Encode to base64
        jpeg_base64 = base64.b64encode(output_buffer.read()).decode('utf-8')

        return {
            'statusCode': 200,
            'headers': {
                'Content-Type': 'image/jpeg',
                'Content-Disposition': 'inline; filename="converted.jpg"'
            },
            'body': jpeg_base64,
            'isBase64Encoded': True
        }

    except Exception as e:
        print(f"Error converting image: {str(e)}")
        return {
            'statusCode': 500,
            'body': json.dumps({
                'error': 'Failed to convert image',
                'message': str(e)
            })
        }
