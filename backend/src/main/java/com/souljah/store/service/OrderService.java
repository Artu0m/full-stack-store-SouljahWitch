package com.souljah.store.service;

import com.souljah.store.model.*;
import com.souljah.store.repository.CartRepository;
import com.souljah.store.repository.OrderRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestTemplate;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class OrderService {
    private final OrderRepository orderRepository;
    private final CartRepository cartRepository;
    private final JavaMailSender mailSender;

    @Value("${admin.email}")
    private String adminEmail;

    private final RestTemplate restTemplate = new RestTemplate();

    @Transactional
    public Order createOrder(User user) {
        Cart cart = cartRepository.findByUserId(user.getId())
                .orElseThrow(() -> new RuntimeException("Корзина пуста"));

        Order order = new Order();
        order.setUser(user);
        order.setStatus("PENDING");

        List<OrderItem> orderItems = new ArrayList<>();
        int totalPrice = 0;
        for (CartItem cartItem : cart.getItems()) {
            OrderItem oi = new OrderItem();
            oi.setOrder(order);
            oi.setProduct(cartItem.getProduct());
            oi.setQuantity(cartItem.getQuantity());
            oi.setPrice(cartItem.getProduct().getPrice());
            oi.setSize(cartItem.getSize());
            totalPrice += oi.getPrice() * oi.getQuantity();
            orderItems.add(oi);
        }
        order.setItems(orderItems);

        cart.getItems().clear();
        cartRepository.save(cart);

        Order savedOrder = orderRepository.save(order);

        // Telegram
        try {
            String telegramUrl = "http://telegram_service:8000/send_order_notification";
            Map<String, Object> notif = Map.of(
                    "orderId", savedOrder.getId(),
                    "userEmail", user.getEmail(),
                    "totalPrice", totalPrice
            );
            restTemplate.postForObject(telegramUrl, notif, String.class);
        } catch (Exception e) {
            System.err.println("Telegram error: " + e.getMessage());
        }

        // Email пользователю
        sendEmail(user.getEmail(), "Заказ #" + savedOrder.getId() + " оформлен",
                "Ваш заказ №" + savedOrder.getId() + " на сумму " + totalPrice + " руб. принят. Статус: " + savedOrder.getStatus());

        // Email админу
        sendEmail(adminEmail, "Новый заказ #" + savedOrder.getId(),
                "Пользователь " + user.getEmail() + " оформил заказ №" + savedOrder.getId() + " на сумму " + totalPrice + " руб.");

        return savedOrder;
    }

    @Transactional
    public void updateOrderStatus(Long orderId, String status) {
        Order order = orderRepository.findById(orderId).orElseThrow();
        order.setStatus(status);
        orderRepository.save(order);

        sendEmail(order.getUser().getEmail(), "Статус заказа #" + order.getId() + " изменён",
                "Статус вашего заказа №" + order.getId() + " теперь: " + status);
    }

    private void sendEmail(String to, String subject, String text) {
        try {
            SimpleMailMessage message = new SimpleMailMessage();
            message.setFrom("noreply@souljahwitch.com");
            message.setTo(to);
            message.setSubject(subject);
            message.setText(text);
            mailSender.send(message);
        } catch (Exception e) {
            System.err.println("Email error: " + e.getMessage());
        }
    }
}
