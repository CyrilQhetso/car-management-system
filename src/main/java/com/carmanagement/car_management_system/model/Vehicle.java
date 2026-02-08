package com.carmanagement.car_management_system.model;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Entity
@Table(name = "vehicles")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Vehicle {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private String make;
    
    @Column(nullable = false)
    private String model;
    
    @Column(name = "year_of_manufacture", nullable = false)
    private Integer yearOfManufacture;
    
    @Column(name = "entered_by", nullable = false)
    private String enteredBy;
    
    public Vehicle(String make, String model, Integer yearOfManufacture, String enteredBy) {
        this.make = make;
        this.model = model;
        this.yearOfManufacture = yearOfManufacture;
        this.enteredBy = enteredBy;
    }
}
