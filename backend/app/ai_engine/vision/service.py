import asyncio
from concurrent.futures import ThreadPoolExecutor
from typing import List, Dict, Union
from app.ai_engine.model_loader import model_loader
from vllm import SamplingParams
import base64
from PIL import Image
import io

class VisionEngine:
    def __init__(self):
        self.loader = model_loader
        # Prompt templates
        self.dense_caption_prompt = "Describe this image in extreme detail, focusing on lighting, composition, colors, textures, and mood. Also identify key objects and their attributes."
        self.realtime_guidance_prompt = "Analyze this image frame for photography composition. Briefly give 1-2 suggestions to improve the shot (e.g., 'Move closer', 'Better lighting needed')."
        
        # Executor for blocking vLLM calls
        # vLLM's LLM class is not async, and its CUDA operations block.
        # We use a ThreadPoolExecutor to offload this from the main asyncio loop.
        self.executor = ThreadPoolExecutor(max_workers=1)

    async def analyze_image_dense(self, image_bytes: bytes) -> str:
        """
        Generates a dense caption for the image to be used as context for GPT-4o.
        """
        if self.loader.mock_mode or self.loader.vision_mock_mode:
            print("VisionEngine: Running in Mock/Fallback Mode (Random description)")
            import random
            descriptions = [
                "A bright sunny day with a clear blue sky.",
                "A busy street scene with people walking and cars driving.",
                "A close-up of a delicious looking meal on a wooden table.",
                "A calm ocean view with waves gently crashing on the shore.",
                "A modern office workspace with a laptop and coffee mug."
            ]
            return random.choice(descriptions)
        
        # Prepare inputs
        b64_img = base64.b64encode(image_bytes).decode('utf-8')
        image_url = f"data:image/jpeg;base64,{b64_img}"

        messages = [
            {
                "role": "user",
                "content": [
                    {"type": "image_url", "image_url": {"url": image_url}},
                    {"type": "text", "text": self.dense_caption_prompt},
                ],
            }
        ]

        sampling_params = SamplingParams(temperature=0.7, max_tokens=500)
        
        # Run blocking inference in executor
        loop = asyncio.get_running_loop()
        output_text = await loop.run_in_executor(
            self.executor,
            self._run_inference,
            messages,
            sampling_params
        )
        
        return output_text

    async def analyze_stream_frame(self, image_bytes: bytes) -> str:
        """
        Fast analysis for realtime guidance.
        """
        if self.loader.mock_mode or self.loader.vision_mock_mode:
            import random
            suggestions = [
                "Move closer to the subject.",
                "Ensure the subject is well lit.",
                "Try capturing from a lower angle.",
                "Keep the camera steady.",
                "Great composition!"
            ]
            return random.choice(suggestions)

        b64_img = base64.b64encode(image_bytes).decode('utf-8')
        image_url = f"data:image/jpeg;base64,{b64_img}"

        messages = [
            {
                "role": "user",
                "content": [
                    {"type": "image_url", "image_url": {"url": image_url}},
                    {"type": "text", "text": self.realtime_guidance_prompt},
                ],
            }
        ]

        # Lower max_tokens for speed
        sampling_params = SamplingParams(temperature=0.1, max_tokens=50)
        
        loop = asyncio.get_running_loop()
        output_text = await loop.run_in_executor(
            self.executor,
            self._run_inference,
            messages,
            sampling_params
        )
        
        return output_text

    async def generate_copy_from_image_and_prompt(self, image_bytes: bytes, system_prompt: str, mode: str = "social") -> str:
        """
        One-pass generation: Sends image + prompt directly to Vision Model.
        Using Qwen2.5-VL-32B for detailed, nuanced understanding.
        For description mode: uses temperature=0.2, max_tokens=1536 (CoT needs more tokens).
        """
        if self.loader.mock_mode or self.loader.vision_mock_mode:
             return "Mock Copy: This is a beautiful image! #LifeIsGood"

        try:
            b64_img = base64.b64encode(image_bytes).decode('utf-8')
            image_url = f"data:image/jpeg;base64,{b64_img}"
            
            print(f"DEBUG: Vision processing image of size {len(image_bytes)} bytes")

            messages = [
                {
                    "role": "user",
                    "content": [
                        {"type": "image_url", "image_url": {"url": image_url}},
                        {"type": "text", "text": system_prompt},
                    ],
                }
            ]

            if mode == "description":
                sampling_params = SamplingParams(temperature=0.2, max_tokens=1536)
            else:
                sampling_params = SamplingParams(temperature=0.1, max_tokens=1024)
            
            loop = asyncio.get_running_loop()
            output_text = await loop.run_in_executor(
                self.executor,
                self._run_inference,
                messages,
                sampling_params
            )
            
            return output_text
        except Exception as e:
            print(f"ERROR in generate_copy_from_image_and_prompt: {e}")
            return f"Error analyzing image: {str(e)}"

    async def generate_text_completion(self, prompt: str) -> str:
        """
        Uses the vision model as a standard LLM to generate text from a prompt.
        This is a fallback when OpenAI is unavailable.
        """
        if self.loader.mock_mode or self.loader.vision_mock_mode:
            return "This is a mock copy generated because the AI engine is in mock mode. Please configure your API key or GPU."

        messages = [
            {
                "role": "user",
                "content": [
                    {"type": "text", "text": prompt},
                ],
            }
        ]

        sampling_params = SamplingParams(temperature=0.8, max_tokens=800)
        
        loop = asyncio.get_running_loop()
        output_text = await loop.run_in_executor(
            self.executor,
            self._run_inference,
            messages,
            sampling_params
        )
        
        return output_text

    def _run_inference(self, messages, sampling_params):
        """Helper method to run inside the executor."""
        llm = self.loader.get_vision_model()
        outputs = llm.chat(messages=messages, sampling_params=sampling_params)
        return outputs[0].outputs[0].text


vision_engine = VisionEngine()
