from fastapi import APIRouter, UploadFile, File, Form, HTTPException
from fastapi.responses import Response
from app.ai_engine.art.service import art_engine

router = APIRouter()

@router.post("/enhance-image")
async def enhance_image(
    image: UploadFile = File(...),
    prompt: str = Form(..., description="Prompt for enhancement")
):
    """
    接收图片和 prompt，使用 ArtEngine 进行美化/生成背景。
    返回 JPEG 图片流。
    """
    if not image.content_type.startswith("image/") and image.content_type != "application/octet-stream":
        raise HTTPException(status_code=400, detail="Uploaded file must be an image.")

    try:
        image_content = await image.read()
        enhanced_image_bytes = art_engine.enhance_image(image_content, prompt)
        
        return Response(content=enhanced_image_bytes, media_type="image/jpeg")
    except Exception as e:
        print(f"Error enhancing image: {e}")
        raise HTTPException(status_code=500, detail=str(e))
