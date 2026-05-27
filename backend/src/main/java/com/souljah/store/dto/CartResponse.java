package com.souljah.store.dto;

import lombok.Getter;
import lombok.Setter;
import java.util.List;

@Getter @Setter
public class CartResponse {
    private List<CartItemDto> items;
    private Integer totalPrice;
}