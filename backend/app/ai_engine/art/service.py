import io
from PIL import Image
from app.ai_engine.model_loader import model_loader
from rembg import remove
import torch

class ArtEngine:
    def __init__(self):
        self.loader = model_loader

    def remove_background(self, image_bytes: bytes) -> bytes:
        """Removes background from the product image."""
        # Removed Mock Mode check
        
        input_image = Image.open(io.BytesIO(image_bytes))
        # rembg automatically uses ONNX runtime, which uses CUDA if available and installed
        output_image = remove(input_image)
        
        output_buffer = io.BytesIO()
        output_image.save(output_buffer, format="PNG")
        return output_buffer.getvalue()

    def enhance_image(self, image_bytes: bytes, prompt: str) -> bytes:
        """
        Enhances the image using Art Model.
        Currently disabled as per user request to focus on Vision.
        """
        # Always return grayscale mock or original image to avoid errors
        print("ArtEngine: Enhancements disabled. Returning grayscale preview.")
        try:
            img = Image.open(io.BytesIO(image_bytes))
            gray_img = img.convert("L")
            output_buffer = io.BytesIO()
            gray_img.save(output_buffer, format="JPEG")
            return output_buffer.getvalue()
        except Exception as e:
            print(f"Error in mock enhance: {e}")
            return image_bytes

art_engine = ArtEngine()
