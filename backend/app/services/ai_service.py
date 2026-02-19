import base64
from typing import Dict
from app.core.config import settings
from openai import AsyncOpenAI
from app.ai_engine.vision.service import vision_engine
# from app.ai_engine.art.service import art_engine # Optional for future use

class AIService:
    def __init__(self):
        self.client = AsyncOpenAI(api_key=settings.OPENAI_API_KEY)
        self.prompts = {
            "social": """
                你是一个资深的社交媒体文案专家（小红书风格）。
                请仔细观察这张图片，捕捉画面中的情感、氛围、色彩和细节。
                
                生成一段引人入胜的文案，要求：
                1.  **标题**：使用 Emoji，简短有力，吸引眼球。
                2.  **正文**：情感真挚，语言优美，可以稍微带点文艺或幽默。多使用 Emoji 增加亲和力。
                3.  **结构**：分段清晰，易于阅读。
                4.  **标签**：文末附上 3-5 个热门且相关的 Hashtag。
                
                如果是风景，强调治愈与自由；如果是人物，强调情绪与故事；如果是美食，强调色香味与幸福感。
            """,
            "business": """
                你是一个专业的电商营销专家。
                请根据这张商品图片，撰写一段高转化率的商品详情文案。
                
                要求遵循 AIDA 原则：
                1.  **Attention (标题)**：痛点直击或利益点前置，吸引点击。
                2.  **Interest (卖点)**：详细描述商品的外观、材质、功能，突出独特优势。
                3.  **Desire (场景)**：描绘使用场景，激发购买欲望。
                4.  **Action (行动)**：强有力的行动呼吁 (CTA)。
                
                语言风格专业、可信且具有煽动性。
            """,
            "description": """
请对这张图片进行**商业级、客观且富有逻辑**的视觉描述。
**请使用简体中文输出。**

请按以下**思维链**进行分析（内部思考过程可简要写出，最终以清晰结论呈现）：

**第一步：枚举 (Enumeration)**
- 列出画面中所有可识别的物体、人物、文字、品牌标识，并标注其大致位置（前景/中景/背景）。

**第二步：关联 (Relation)**
- 分析物体之间的空间关系、主次关系、功能关联（例如：产品与包装、人物与道具）。

**第三步：归纳 (Synthesis)**
- 综合以上信息，用 1–2 句话概括画面的**核心内容**和**可能的商业/使用场景**（如：产品展示、生活场景、办公环境等）。

**第四步：结构化输出**
按以下格式输出最终描述：
1. **主体**：[主体描述 + 位置 + 关键属性]
2. **环境**：[背景、光源、氛围]
3. **细节**：[可见文字、品牌、材质等]
4. **场景推断**：[基于视觉事实的合理推断，标注为"推断"]

**注意**：只陈述视觉事实；推断需明确标注；看不清处写"不可见"或"模糊"。
            """
        }

    async def generate_copy_from_image(self, image_content: bytes, mode: str) -> Dict:
        # Check if OpenAI is available
        has_openai_key = self.client.api_key and self.client.api_key != "None" and len(self.client.api_key) > 10

        # FORCE LOCAL GENERATION as per user request to focus on precise description via Vision Model
        # (We can switch this back later if desired, but for now we prioritize the 32B model)
        has_openai_key = False 
        
        if has_openai_key:
             # ... (OpenAI logic kept for reference but skipped) ...
             pass
        
        if not has_openai_key:
            # Plan B: Local Vision Model One-Pass (Image + Prompt -> Copy)
            print("Running local one-pass generation (Qwen2.5-VL-32B)...")
            # Select the correct prompt template based on mode
            prompt_template = self.prompts.get(mode, self.prompts["social"])
            
            # Using the 32B model for high-quality, nuanced description and copy generation
            content = await vision_engine.generate_copy_from_image_and_prompt(image_content, prompt_template, mode)
            
            model_used = "Qwen2.5-VL-32B-Instruct (Local)"
            desc_preview = "Direct Image Analysis (High Precision)"

        return {
            "mode": mode,
            "content": content,
            "tags": self._extract_tags(content),
            "metadata": {
                "model": model_used,
                "vision_model": "Qwen2.5-VL-32B-Instruct (Local)",
                "vision_description": desc_preview
            }
        }

    def _extract_tags(self, text: str) -> list:
        import re
        return re.findall(r"#\w+", text)
