package com.souljah.store.controller;

import com.souljah.store.model.User;
import com.souljah.store.dto.AddToCartRequest;
import com.souljah.store.dto.CartResponse;
import com.souljah.store.repository.UserRepository;
import com.souljah.store.service.CartService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/cart")
@RequiredArgsConstructor
public class CartController {
    private final CartService cartService;
    private final UserRepository userRepository;

    private User getCurrentUser() {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        return userRepository.findByEmail(email).orElseThrow();
    }

    @PostMapping("/add")
    public ResponseEntity<Void> add(@RequestBody AddToCartRequest request) {
        cartService.addToCart(getCurrentUser(), request.getProductId(), request.getQuantity(), request.getSize());
        return ResponseEntity.ok().build();
    }

    @DeleteMapping("/remove/{productId}")
    public ResponseEntity<Void> remove(@PathVariable Long productId) {
        cartService.removeFromCart(getCurrentUser(), productId);
        return ResponseEntity.ok().build();
    }

    @DeleteMapping("/clear")
    public ResponseEntity<Void> clear() {
        cartService.clearCart(getCurrentUser());
        return ResponseEntity.ok().build();
    }

    @GetMapping
    public ResponseEntity<CartResponse> get() {
        return ResponseEntity.ok(cartService.getCart(getCurrentUser()));
    }
}
