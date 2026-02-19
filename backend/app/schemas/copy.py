from pydantic import BaseModel
from typing import List, Optional

class CopyGenerationRequest(BaseModel):
    mode: str = "social" # Default to social

class CopyGenerationResponse(BaseModel):
    mode: str
    content: str
    tags: Optional[List[str]] = []
    metadata: Optional[dict] = {}
