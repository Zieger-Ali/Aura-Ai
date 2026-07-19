from fastapi import FastAPI, UploadFile, File, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Optional
import os

from liveness_detector import LivenessDetector

app = FastAPI(title="Aura AI Dating App MVP Backend")

# Enable CORS for Flutter web or physical devices
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Instantiate the liveness detector
detector = LivenessDetector()

# Schemas
class OnboardingRequest(BaseModel):
    step: int
    user_input: Optional[str] = None

class OnboardingResponse(BaseModel):
    message: str
    step: int
    is_completed: bool

class Profile(BaseModel):
    id: int
    name: str
    age: int
    bio: str
    image_url: str

class IcebreakerRequest(BaseModel):
    match_name: str
    match_bio: str

class IcebreakerResponse(BaseModel):
    icebreaker: str


@app.post("/verify_liveness")
async def verify_liveness(file: UploadFile = File(...)):
    """
    Endpoint for uploading camera frame bytes to verify face presence and smile-based liveness.
    """
    try:
        content = await file.read()
        result = detector.verify_frame(content)
        return result
    except Exception as e:
        return {"verified": False, "message": f"Error processing frame: {str(e)}"}


@app.post("/onboarding_chat", response_model=OnboardingResponse)
async def onboarding_chat(req: OnboardingRequest):
    """
    Gamified onboarding conversation flow. Hardcodes a interactive step-by-step chat registration.
    """
    step = req.step
    user_input = req.user_input

    # Flow sequence
    if step == 0:
        return OnboardingResponse(
            message="Hey! I'm Aura, your AI Matchmaker. 🔮 Ready to find your perfect match? Let's start with your name! What should I call you?",
            step=1,
            is_completed=False
        )
    elif step == 1:
        name = user_input if user_input else "there"
        return OnboardingResponse(
            message=f"Nice to meet you, {name}! Let's find your vibe. What are your absolute favorite hobbies or activities?",
            step=2,
            is_completed=False
        )
    elif step == 2:
        return OnboardingResponse(
            message="Ooh, that sounds fascinating! Now tell me, what traits do you value most in a partner? (e.g. ambition, creativity, humor, kindness)",
            step=3,
            is_completed=False
        )
    elif step == 3:
        return OnboardingResponse(
            message="So true! Vibe alignment is everything. Last question: what is your absolute dream first date scenario?",
            step=4,
            is_completed=False
        )
    elif step == 4:
        return OnboardingResponse(
            message="Perfect! I've successfully calibrated your compatibility index. Welcome to Aura AI! Swipe right to find your vibe.",
            step=5,
            is_completed=True
        )
    else:
        return OnboardingResponse(
            message="Profile is fully set up! Go check out your feed.",
            step=5,
            is_completed=True
        )


@app.get("/profiles", response_model=List[Profile])
async def get_profiles():
    """
    Returns high-quality, diverse dating profiles for the matching feed.
    """
    return [
        Profile(
            id=1,
            name="Elena",
            age=25,
            bio="AI researcher by day, techno DJ by night. Let's talk about neural networks and vinyl records! 🎧🤖",
            image_url="https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&q=80&w=600"
        ),
        Profile(
            id=2,
            name="Liam",
            age=28,
            bio="Landscape photographer. Always chasing sunbeams, mountain peaks, and the perfect shot of espresso. ☕⛰️",
            image_url="https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&q=80&w=600"
        ),
        Profile(
            id=3,
            name="Sophia",
            age=26,
            bio="Avid climber and sushi enthusiast. Looking for someone to scale routes with and explore hidden food gems. 🧗‍♀️🍣",
            image_url="https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=600"
        ),
        Profile(
            id=4,
            name="Marcus",
            age=30,
            bio="Product designer, puppy dad, and gourmet cook. Let's make an amazing dinner together or order massive takeout. 🐕🍝",
            image_url="https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&q=80&w=600"
        )
    ]


@app.post("/generate_icebreaker", response_model=IcebreakerResponse)
async def generate_icebreaker(req: IcebreakerRequest):
    """
    Generates a personalized, creative icebreaker question based on the match's bio context.
    """
    bio_lower = req.match_bio.lower()
    name = req.match_name

    if "ai" in bio_lower or "neural" in bio_lower or "techno" in bio_lower or "dj" in bio_lower:
        icebreaker = f"Hey {name}! 🤖 Are you a neural network? Because you've got my matching index fully optimized! Also, what's your current favorite techno track?"
    elif "photographer" in bio_lower or "espresso" in bio_lower or "coffee" in bio_lower:
        icebreaker = f"Hey {name}! ☕ If our vibe was a photo, what lens would we use to capture it? And how do you take your espresso?"
    elif "climber" in bio_lower or "climbing" in bio_lower or "sushi" in bio_lower:
        icebreaker = f"Hey {name}! 🧗‍♀️ High-altitude climbing or high-quality sushi—which one are we doing for our first date?"
    elif "designer" in bio_lower or "cook" in bio_lower or "pasta" in bio_lower:
        icebreaker = f"Hey {name}! 🐕 If you had to cook me your signature dish to win me over, what would it be? (Bonus points if your dog gets to judge!)"
    else:
        icebreaker = f"Hey {name}! My Aura compatibility index is off the charts for us. Let's test it: what's your go-to weekend activity?"

    return IcebreakerResponse(icebreaker=icebreaker)
