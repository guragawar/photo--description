from app.core.celery_app import celery_app
from app.ai_engine.vision.service import vision_engine
from app.ai_engine.art.service import art_engine
import base64
import asyncio

# Wrapper for async functions to be called from sync Celery tasks
def run_async(coro):
    loop = asyncio.new_event_loop()
    try:
        asyncio.set_event_loop(loop)
        return loop.run_until_complete(coro)
    finally:
        loop.close()

@celery_app.task
def task_generate_dense_caption(image_b64: str) -> str:
    """
    Celery task to generate dense caption using Qwen2-VL.
    """
    image_bytes = base64.b64decode(image_b64)
    # Run the async vision engine method
    result = run_async(vision_engine.analyze_image_dense(image_bytes))
    return result

@celery_app.task
def task_enhance_image(image_b64: str, prompt: str) -> str:
    """
    Celery task to enhance image using Flux.1-schnell.
    Returns base64 encoded string of the result image.
    """
    image_bytes = base64.b64decode(image_b64)
    result_bytes = art_engine.enhance_image(image_bytes, prompt)
    return base64.b64encode(result_bytes).decode('utf-8')

@celery_app.task
def task_remove_background(image_b64: str) -> str:
    image_bytes = base64.b64decode(image_b64)
    result_bytes = art_engine.remove_background(image_bytes)
    return base64.b64encode(result_bytes).decode('utf-8')
