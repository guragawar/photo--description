import os
import torch
from vllm import LLM, SamplingParams
from diffusers import AutoPipelineForImage2Image
from threading import Lock

class ModelLoader:
    _instance = None
    _lock = Lock()

    def __new__(cls):
        with cls._lock:
            if cls._instance is None:
                cls._instance = super(ModelLoader, cls).__new__(cls)
                cls._instance._initialized = False
        return cls._instance

    def __init__(self):
        if self._initialized:
            return
        
        self.device = "cuda" if torch.cuda.is_available() else "cpu"
        self.mock_mode = False 
        self.vision_mock_mode = False
        self.art_mock_mode = True # Explicitly disable Art Model to focus on Vision
        self.vision_model = None
        self.art_model = None
        self._initialized = True
        print(f"ModelLoader initialized on {self.device} (Eager Loading Mode)")

        if self.device == "cuda":
            # Eager load models
            self.load_vision_model()
            # self.load_art_model() # Disabled to save memory for 32B Vision Model
        else:
            print("WARNING: CUDA not detected. Models will fail to load.")

    def load_vision_model(self):
        """Loads Qwen2.5-VL-32B-Instruct using vLLM."""
        if self.vision_model is not None:
            return self.vision_model
        
        print("Loading Vision Model (Qwen2.5-VL-32B-Instruct)...")
        try:
            model_name = "Qwen/Qwen2.5-VL-32B-Instruct" 
            
            # vLLM optimization for RTX 6000 (96GB VRAM)
            # Allocating 90% VRAM to Vision Model for maximum performance and context.
            self.vision_model = LLM(
                model=model_name,
                trust_remote_code=True,
                tensor_parallel_size=1, 
                gpu_memory_utilization=0.90, 
                max_model_len=8192, # Increased context length for detailed descriptions
                dtype="bfloat16"
            )
            print("Vision Model loaded successfully.")
        except Exception as e:
            print(f"Failed to load Vision Model: {e}")
            self.vision_mock_mode = True
            
        return self.vision_model

    def load_art_model(self):
        """Disabled Art Model Loading."""
        print("Art Model loading is disabled in current configuration.")
        return None

    def get_vision_model(self):
        if self.vision_model is None:
            return self.load_vision_model()
        return self.vision_model

    def get_art_model(self):
        if self.art_model is None:
            return self.load_art_model()
        return self.art_model

# Global instance
model_loader = ModelLoader()
