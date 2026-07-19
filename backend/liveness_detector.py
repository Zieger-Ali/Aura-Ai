import cv2
import numpy as np
import mediapipe as mp
import math

class LivenessDetector:
    def __init__(self):
        # Initialize MediaPipe Face Mesh
        self.mp_face_mesh = mp.solutions.face_mesh
        self.face_mesh = self.mp_face_mesh.FaceMesh(
            max_num_faces=1,
            refine_landmarks=True,
            min_detection_confidence=0.5,
            min_tracking_confidence=0.5
        )

    def _distance(self, p1, p2):
        return math.sqrt((p1.x - p2.x)**2 + (p1.y - p2.y)**2 + (p1.z - p2.z)**2)

    def verify_frame(self, image_bytes: bytes):
        # Convert raw bytes to image
        nparr = np.frombuffer(image_bytes, np.uint8)
        img = cv2.imdecode(nparr, cv2.IMREAD_COLOR)
        if img is None:
            return {"verified": False, "message": "Failed to decode frame image"}

        # MediaPipe expects RGB
        img_rgb = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
        results = self.face_mesh.process(img_rgb)

        if not results.multi_face_landmarks:
            return {"verified": False, "message": "No face detected. Please look at the camera."}

        # Process the primary detected face
        face_landmarks = results.multi_face_landmarks[0]
        landmarks = face_landmarks.landmark

        # Get relevant landmarks:
        # 61: Left corner of the mouth
        # 291: Right corner of the mouth
        # 13: Upper lip center
        # 14: Lower lip center
        # 234: Left side of the face
        # 454: Right side of the face
        pt_left_corner = landmarks[61]
        pt_right_corner = landmarks[291]
        pt_upper_lip = landmarks[13]
        pt_lower_lip = landmarks[14]
        pt_face_left = landmarks[234]
        pt_face_right = landmarks[454]

        # Calculate distances
        mouth_width = self._distance(pt_left_corner, pt_right_corner)
        mouth_height = self._distance(pt_upper_lip, pt_lower_lip)
        face_width = self._distance(pt_face_left, pt_face_right)

        if face_width == 0:
            return {"verified": False, "message": "Invalid face structure detected"}

        # Calculate scale-invariant mouth ratio
        mouth_ratio = mouth_width / face_width

        # Smile detection threshold:
        # A neutral mouth is usually 35%-38% of the face width.
        # A smiling mouth widens and typically exceeds 41%-42% of the face width.
        smile_threshold = 0.405
        is_smiling = mouth_ratio > smile_threshold

        if is_smiling:
            return {
                "verified": True,
                "message": "Liveness verified! Matchmaker onboarding initialized...",
                "metrics": {
                    "mouth_to_face_ratio": round(mouth_ratio, 3),
                    "mouth_height_ratio": round(mouth_height / face_width, 3)
                }
            }
        else:
            return {
                "verified": False,
                "message": "Face detected! Please smile widely to verify liveness.",
                "metrics": {
                    "mouth_to_face_ratio": round(mouth_ratio, 3),
                    "mouth_height_ratio": round(mouth_height / face_width, 3)
                }
            }
