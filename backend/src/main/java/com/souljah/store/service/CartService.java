package com.souljah.store.service;

import com.souljah.store.model.*;
import com.souljah.store.dto.CartItemDto;
import com.souljah.store.dto.CartResponse;
import com.souljah.store.repository.CartRepository;
import com.souljah.store.repository.ProductRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Optional;

@Service
@RequiredArgsConstructor
public class CartService {
    private final CartRepository cartRepository;
    private final ProductRepository productRepository;

    private Cart getOrCreateCart(User user) {
        return cartRepository.findByUserId(user.getId())
                .orElseGet(() -> {
                    Cart newCart = new Cart();
                    newCart.setUser(user);
                    newCart.setItems(new ArrayList<>());
                    return cartRepository.save(newCart);
                });
    }

    @Transactional
    public CartResponse getCart(User user) {
        Optional<Cart> optCart = cartRepository.findByUserIdWithItems(user.getId());
        if (optCart.isEmpty()) {
            CartResponse empty = new CartResponse();
            empty.setItems(Collections.emptyList());
            empty.setTotalPrice(0);
            return empty;
        }
        Cart cart = optCart.get();
        CartResponse response = new CartResponse();
        response.setItems(cart.getItems().stream().map(item -> {
            CartItemDto dto = new CartItemDto();
            dto.setProductId(item.getProduct().getId());
            dto.setProductName(item.getProduct().getName());
            dto.setPrice(item.getProduct().getPrice());
            dto.setQuantity(item.getQuantity());
            dto.setSize(item.getSize());
            return dto;
        }).toList());
        response.setTotalPrice(cart.getItems().stream()
                .mapToInt(i -> i.getProduct().getPrice() * i.getQuantity())
                .sum());
        return response;
    }

    @Transactional
    public void addToCart(User user, Long productId, Integer quantity, String size) {
        Cart cart = getOrCreateCart(user);
        Product product = productRepository.findById(productId).orElseThrow();
        CartItem existing = cart.getItems().stream()
                .filter(i -> i.getProduct().getId().equals(productId) && 
                             (size == null || size.equals(i.getSize())))
                .findFirst().orElse(null);
        if (existing != null) {
            existing.setQuantity(existing.getQuantity() + quantity);
        } else {
            CartItem item = new CartItem();
            item.setCart(cart);
            item.setProduct(product);
            item.setQuantity(quantity);
            item.setSize(size);
            cart.getItems().add(item);
        }
        cartRepository.save(cart);
    }

    @Transactional
    public void removeFromCart(User user, Long productId) {
        Cart cart = getOrCreateCart(user);
        cart.getItems().removeIf(i -> i.getProduct().getId().equals(productId));
        cartRepository.save(cart);
    }

    @Transactional
    public void clearCart(User user) {
        Cart cart = getOrCreateCart(user);
        cart.getItems().clear();
        cartRepository.save(cart);
    }
}
