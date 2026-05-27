package com.souljah.store.controller;

import com.souljah.store.service.OrderService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/payment")
@RequiredArgsConstructor
public class PaymentController {
    private final OrderService orderService;

    @PostMapping("/pay")
    public ResponseEntity<?> pay(@RequestParam Long orderId, @RequestParam(defaultValue = "true") boolean success) {
        if (success) {
            orderService.updateOrderStatus(orderId, "PAID");
            return ResponseEntity.ok(Map.of("message", "Оплата успешна", "orderId", orderId));
        } else {
            return ResponseEntity.badRequest().body(Map.of("error", "Оплата отменена"));
        }
    }
}