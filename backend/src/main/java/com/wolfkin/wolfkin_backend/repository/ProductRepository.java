package com.wolfkin.wolfkin_backend.repository;

import com.wolfkin.wolfkin_backend.model.Product;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ProductRepository extends JpaRepository<Product, Long> {
}

