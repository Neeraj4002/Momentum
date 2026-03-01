"""
Authentication Service
"""
from sqlalchemy.orm import Session
from datetime import datetime
from typing import Optional, Tuple

from app.models.user import User
from app.models.progress import Streak
from app.schemas.user import UserCreate, UserLogin, Token
from app.utils.security import (
    hash_password, verify_password,
    create_access_token, create_refresh_token, verify_token
)


class AuthService:
    """Service for handling authentication operations."""
    
    def __init__(self, db: Session):
        self.db = db
    
    def register(self, user_data: UserCreate) -> Tuple[User, Token]:
        """
        Register a new user.
        
        Args:
            user_data: User registration data
            
        Returns:
            Tuple of created User and Token objects
            
        Raises:
            ValueError: If email already exists
        """
        # Check if email exists
        existing = self.db.query(User).filter(User.email == user_data.email).first()
        if existing:
            raise ValueError("Email already registered")
        
        # Create user
        user = User(
            email=user_data.email,
            hashed_password=hash_password(user_data.password),
            full_name=user_data.full_name
        )
        self.db.add(user)
        self.db.flush()
        
        # Initialize streak tracking
        streak = Streak(user_id=user.id)
        self.db.add(streak)
        
        self.db.commit()
        self.db.refresh(user)
        
        # Generate tokens
        token = self._create_tokens(user.id)
        
        return user, token
    
    def login(self, login_data: UserLogin) -> Tuple[User, Token]:
        """
        Authenticate user and return tokens.
        
        Args:
            login_data: Login credentials
            
        Returns:
            Tuple of User and Token objects
            
        Raises:
            ValueError: If credentials are invalid
        """
        # Find user
        user = self.db.query(User).filter(User.email == login_data.email).first()
        if not user:
            raise ValueError("Invalid email or password")
        
        # Verify password
        if not verify_password(login_data.password, user.hashed_password):
            raise ValueError("Invalid email or password")
        
        # Check if active
        if not user.is_active:
            raise ValueError("Account is deactivated")
        
        # Update last login
        user.last_login_at = datetime.utcnow()
        self.db.commit()
        
        # Generate tokens
        token = self._create_tokens(user.id)
        
        return user, token
    
    def refresh_token(self, refresh_token: str) -> Token:
        """
        Refresh access token using refresh token.
        
        Args:
            refresh_token: Valid refresh token
            
        Returns:
            New Token object with fresh tokens
            
        Raises:
            ValueError: If refresh token is invalid
        """
        # Verify refresh token
        payload = verify_token(refresh_token, token_type="refresh")
        if payload is None:
            raise ValueError("Invalid or expired refresh token")
        
        user_id = int(payload.get("sub"))
        
        # Verify user still exists and is active
        user = self.db.query(User).filter(User.id == user_id).first()
        if not user or not user.is_active:
            raise ValueError("User not found or deactivated")
        
        # Generate new tokens
        return self._create_tokens(user_id)
    
    def get_user_by_id(self, user_id: int) -> Optional[User]:
        """Get user by ID."""
        return self.db.query(User).filter(User.id == user_id).first()
    
    def get_user_by_email(self, email: str) -> Optional[User]:
        """Get user by email."""
        return self.db.query(User).filter(User.email == email).first()
    
    def update_password(self, user: User, old_password: str, new_password: str) -> bool:
        """
        Update user password.
        
        Args:
            user: User object
            old_password: Current password for verification
            new_password: New password to set
            
        Returns:
            True if password updated successfully
            
        Raises:
            ValueError: If old password is incorrect
        """
        if not verify_password(old_password, user.hashed_password):
            raise ValueError("Current password is incorrect")
        
        user.hashed_password = hash_password(new_password)
        self.db.commit()
        return True
    
    def _create_tokens(self, user_id: int) -> Token:
        """Create access and refresh tokens for a user."""
        access_token = create_access_token(subject=user_id)
        refresh_token = create_refresh_token(subject=user_id)
        
        return Token(
            access_token=access_token,
            refresh_token=refresh_token,
            token_type="bearer"
        )
