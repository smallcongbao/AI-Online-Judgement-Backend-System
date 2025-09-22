package com.congbao.user.Controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.web.bind.annotation.*;

@Tag(name = "用户服务")
@RestController
@RequestMapping("/user")
public class UserController {
    @PostMapping("/register")
    @Operation(summary = "用户注册")
    public String getUser(@RequestBody String name){
        return "hello";
    }

    @PostMapping("/login")
    @Operation(summary = "用户登录")
    public String login(@RequestBody String name){
        return "hello";
    }

    @GetMapping("/profile")
    @Operation(summary = "获取用户信息")
    public String profile(@RequestBody String name){
        return "hello";
    }

    @PutMapping("/profile")
    @Operation(summary = "更新用户信息")
    public String updateProfile(@RequestBody String name){
        return "hello";
    }

    @PutMapping("/password")
    @Operation(summary = "修改密码")
    public String updatePassword(@RequestBody String name){
        return "hello";
    }

    @DeleteMapping("/account")
    @Operation(summary = "删除用户")
    public String deleteAccount(@RequestBody String name){
        return "hello";
    }
}
