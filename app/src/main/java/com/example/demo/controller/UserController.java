package com.example.demo.controller;

import com.example.demo.model.User;
import com.example.demo.repository.UserRepository;
import java.util.List;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/users")
public class UserController {
    private final UserRepository repo;
    public UserController(UserRepository repo) { this.repo = repo; }
    @GetMapping public List<User> all() { return repo.findAll(); }
    @PostMapping public User add(@RequestBody User user) { return repo.save(user); }
}
