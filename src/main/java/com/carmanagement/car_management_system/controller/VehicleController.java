package com.carmanagement.car_management_system.controller;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import com.carmanagement.car_management_system.model.Vehicle;
import com.carmanagement.car_management_system.service.VehicleService;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Controller
public class VehicleController {

    @Autowired
    private VehicleService vehicleService;
    
    @GetMapping("/login")
    public String login(@RequestParam(required = false) String error,
                       @RequestParam(required = false) String logout,
                       Model model) {
        if (error != null) {
            model.addAttribute("error", "Invalid username or password");
        }
        if (logout != null) {
            model.addAttribute("message", "You have been logged out successfully");
        }
        return "login";
    }
    
    @GetMapping("/dashboard")
    public String dashboard(Authentication authentication, Model model) {
        String username = authentication.getName();
        boolean isAdmin = authentication.getAuthorities().stream()
            .map(GrantedAuthority::getAuthority)
            .anyMatch(role -> role.equals("ROLE_ADMIN"));
        
        model.addAttribute("username", username);
        
        if (isAdmin) {
            return "redirect:/admin/dashboard";
        } else {
            return "redirect:/data/dashboard";
        }
    }
    
    @GetMapping("/data/dashboard")
    public String dataUserDashboard(Authentication authentication, Model model) {
        String username = authentication.getName();
        List<Vehicle> vehicles = vehicleService.getVehiclesByUser(username);
        
        model.addAttribute("username", username);
        model.addAttribute("vehicles", vehicles);
        model.addAttribute("vehicle", new Vehicle());
        
        return "data-user";
    }
    
    @PostMapping("/data/vehicle/add")
    public String addVehicleDataUser(@ModelAttribute Vehicle vehicle, 
                                     Authentication authentication) {
        String username = authentication.getName();
        vehicle.setEnteredBy(username);
        vehicleService.saveVehicle(vehicle);
        
        return "redirect:/data/dashboard";
    }
    
    @GetMapping("/admin/dashboard")
    public String adminDashboard(Authentication authentication, Model model) {
        String username = authentication.getName();
        List<Vehicle> vehicles = vehicleService.getAllVehicles();
        
        model.addAttribute("username", username);
        model.addAttribute("vehicles", vehicles);
        model.addAttribute("vehicle", new Vehicle());
        
        return "admin";
    }
    
    @PostMapping("/admin/vehicle/add")
    public String addVehicleAdmin(@ModelAttribute Vehicle vehicle, 
                                  Authentication authentication) {
        String username = authentication.getName();
        vehicle.setEnteredBy(username);
        vehicleService.saveVehicle(vehicle);
        
        return "redirect:/admin/dashboard";
    }
    
    // REST API endpoint for getting all vehicles in JSON format
    @GetMapping("/vehicles/all")
    @ResponseBody
    public ResponseEntity<List<Map<String, Object>>> getAllVehiclesJson() {
        List<Vehicle> vehicles = vehicleService.getAllVehicles();
        
        List<Map<String, Object>> vehicleList = vehicles.stream()
            .map(vehicle -> {
                Map<String, Object> vehicleMap = new HashMap<>();
                vehicleMap.put("id", vehicle.getId());
                vehicleMap.put("make", vehicle.getMake());
                vehicleMap.put("model", vehicle.getModel());
                vehicleMap.put("yearOfManufacture", vehicle.getYearOfManufacture());
                vehicleMap.put("enteredBy", vehicle.getEnteredBy());
                return vehicleMap;
            })
            .collect(Collectors.toList());
        
        return ResponseEntity.ok(vehicleList);
    }
}
