from fastapi import APIRouter, UploadFile, File, Form, HTTPException
from typing import Optional
from app.services.ai_service import AIService
from app.schemas.copy import CopyGenerationResponse

router = APIRouter()
ai_service = AIService()

@router.post("/generate-copy", response_model=CopyGenerationResponse)
async def generate_copy(
    image: UploadFile = File(...),
    mode: str = Form(..., description="生成模式: social (C端) 或 business (B端)")
):
    """
    接收图片和模式参数，生成对应的文案。
    """
    if mode not in ["social", "business", "description"]:
        raise HTTPException(status_code=400, detail="Invalid mode. Must be 'social', 'business', or 'description'.")
    
    # 验证文件类型
    print(f"Received file: {image.filename}, content_type: {image.content_type}")
    valid_image_types = ["image/jpeg", "image/png", "image/webp", "application/octet-stream"]
    if not any(image.content_type.startswith(t) for t in valid_image_types):
        print(f"Invalid content type: {image.content_type}")
        raise HTTPException(status_code=400, detail=f"Uploaded file must be an image. Got {image.content_type}")
    
    # Check filename extension if content type is generic
    if image.content_type == "application/octet-stream":
        lower_filename = image.filename.lower()
        if not (lower_filename.endswith(".jpg") or lower_filename.endswith(".jpeg") or lower_filename.endswith(".png") or lower_filename.endswith(".webp")):
             print(f"Invalid filename for octet-stream: {image.filename}")
             # We will be lenient for now and try to process it anyway, or assume it's jpg as frontend sends upload.jpg
             # raise HTTPException(status_code=400, detail=f"Uploaded file must have an image extension. Got {image.filename}")
             pass

    try:
        # 读取图片内容
        image_content = await image.read()
        
        # 调用 AI 服务生成文案
        result = await ai_service.generate_copy_from_image(image_content, mode)
        
        return result
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error generating copy: {str(e)}")
