package com.wolfkin.wolfkin_backend.controller;

import com.wolfkin.wolfkin_backend.dto.RegisterRequest;
import com.wolfkin.wolfkin_backend.dto.AuthResponse;
import com.wolfkin.wolfkin_backend.model.Role;
import com.wolfkin.wolfkin_backend.model.User;
import com.wolfkin.wolfkin_backend.repository.UserRepository;
import com.wolfkin.wolfkin_backend.security.JwtUtil;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/auth")
public class AuthController {
    private final UserRepository userRepo;
    private final PasswordEncoder passwordEncoder;
    private final JwtUtil jwtUtil;

    public AuthController(UserRepository userRepo, PasswordEncoder passwordEncoder, JwtUtil jwtUtil) {
        this.userRepo = userRepo;
        this.passwordEncoder = passwordEncoder;
        this.jwtUtil = jwtUtil;
    }

    @PostMapping("/register")
    public ResponseEntity<?> register(@RequestBody RegisterRequest req) {
        if (userRepo.existsByEmail(req.getEmail())) {
            return ResponseEntity.badRequest().body("Email already registered");
        }
        User u = User.builder()
                .name(req.getName())
                .email(req.getEmail())
                .passwordHash(passwordEncoder.encode(req.getPassword()))
                .role(Role.USER)
                .build();
        userRepo.save(u);
        String token = jwtUtil.generateToken(u.getEmail(), u.getRole().name());
        return ResponseEntity.ok(new AuthResponse(token, u.getRole().name()));
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody RegisterRequest req) {
        return userRepo.findByEmail(req.getEmail())
                .map(u -> {
                    if (passwordEncoder.matches(req.getPassword(), u.getPasswordHash())) {
                        String token = jwtUtil.generateToken(u.getEmail(), u.getRole().name());
                        return ResponseEntity.ok(new AuthResponse(token, u.getRole().name()));
                    } else {
                        return ResponseEntity.status(401).body("Invalid credentials");
                    }
                }).orElse(ResponseEntity.status(401).body("Invalid credentials"));
    }
}

