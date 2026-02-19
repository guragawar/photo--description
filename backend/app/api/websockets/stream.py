from fastapi import APIRouter, WebSocket, WebSocketDisconnect
from app.ai_engine.vision.service import vision_engine
import asyncio

router = APIRouter()

@router.websocket("/ws/guide")
async def websocket_endpoint(websocket: WebSocket):
    await websocket.accept()
    try:
        while True:
            # Receive image bytes (or base64 text)
            # Assuming client sends bytes
            data = await websocket.receive_bytes()
            
            # Run fast analysis
            # analyze_stream_frame returns a string suggestion
            guidance = await vision_engine.analyze_stream_frame(data)
            
            await websocket.send_text(guidance)
    except WebSocketDisconnect:
        print("Client disconnected")
    except Exception as e:
        print(f"WebSocket error: {e}")
        try:
            await websocket.close()
        except:
            pass
