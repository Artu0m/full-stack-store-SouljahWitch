package com.souljah.store.controller;

import com.souljah.store.model.Order;
import com.souljah.store.model.User;
import com.souljah.store.repository.OrderRepository;
import com.souljah.store.repository.UserRepository;
import com.souljah.store.service.OrderService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/orders")
@RequiredArgsConstructor
public class OrderController {
    private final OrderService orderService;
    private final OrderRepository orderRepository;
    private final UserRepository userRepository;

    private User getCurrentUser() {
        String email = SecurityContextHolder.getContext().getAuthentication().getName();
        return userRepository.findByEmail(email).orElseThrow();
    }

    @PostMapping
    public ResponseEntity<?> create() {
        Order order = orderService.createOrder(getCurrentUser());
        return ResponseEntity.ok(Map.of("id", order.getId()));
    }

    // Для администратора – все заказы
    @GetMapping
    public List<Order> getAll() {
        return orderRepository.findAll();
    }

    // Для обычного пользователя – только его заказы
    @GetMapping("/my")
    public List<Order> getMyOrders() {
        User user = getCurrentUser();
        return orderRepository.findAll().stream()
                .filter(o -> o.getUser().getId().equals(user.getId()))
                .collect(Collectors.toList());
    }

    @PutMapping("/{id}/status")
    public ResponseEntity<Void> updateStatus(@PathVariable Long id, @RequestParam String status) {
        orderService.updateOrderStatus(id, status);
        return ResponseEntity.ok().build();
    }
}