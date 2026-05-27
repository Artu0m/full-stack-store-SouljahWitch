package com.souljah.store.controller;

import com.souljah.store.model.Product;
import com.souljah.store.repository.CartItemRepository;
import com.souljah.store.repository.OrderItemRepository;
import com.souljah.store.repository.ProductRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/products")
@RequiredArgsConstructor
public class AdminProductController {
    private final ProductRepository productRepository;
    private final CartItemRepository cartItemRepository;
    private final OrderItemRepository orderItemRepository;

    @GetMapping
    public List<Product> getAll() {
        return productRepository.findAll();
    }

    @PostMapping
    public ResponseEntity<Product> create(@RequestBody Map<String, Object> body) {
        Product p = new Product();
        p.setName((String) body.get("name"));
        p.setDescription((String) body.getOrDefault("description", ""));
        Object priceObj = body.get("price");
        if (priceObj instanceof Integer) {
            p.setPrice((Integer) priceObj);
        } else {
            p.setPrice(Integer.parseInt(priceObj.toString()));
        }
        p.setImageUrl((String) body.getOrDefault("imageUrl", null));
        p.setSize((String) body.getOrDefault("size", null));
        return ResponseEntity.ok(productRepository.save(p));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        cartItemRepository.deleteByProductId(id);
        orderItemRepository.setProductToNull(id);
        productRepository.deleteById(id);
        return ResponseEntity.ok().build();
    }

    @DeleteMapping
    public ResponseEntity<Void> deleteAll() {
        productRepository.deleteAll();
        return ResponseEntity.ok().build();
    }
}
