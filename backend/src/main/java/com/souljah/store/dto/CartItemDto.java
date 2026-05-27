package com.souljah.store.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CartItemDto {
    private Long productId;
    private String productName;
    private Integer price;
    private Integer quantity;
    private String size;
}
