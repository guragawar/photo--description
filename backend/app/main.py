from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.api.endpoints import copy_generator, art
from app.api.websockets import stream

app = FastAPI(
    title="AI Multi-modal Copy Generator API",
    description="基于 AI 视觉的多模态文案生成后端",
    version="1.0.0"
)

# 配置 CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # 在生产环境中应限制来源
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# 注册路由
app.include_router(copy_generator.router, prefix="/api", tags=["Copy Generation"])
app.include_router(art.router, prefix="/api", tags=["Art Generation"])
app.include_router(stream.router, tags=["Realtime Guidance"])

@app.get("/")
async def root():
    return {"message": "Welcome to AI Copy Generator API"}
