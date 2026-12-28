
package com.flexgym.webservice;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.Map;

@RestController
@RequestMapping("/api/calculate")
@CrossOrigin(origins = "*")
public class CalculateController {

    private final Map<String, Double> membershipPrices = Map.of(
            "Basic", 15.0,
            "Standard", 25.0,
            "Premium", 35.0
    );

    @PostMapping("/fee")
    public Map<String, Object> calculateFee(
            @RequestBody Map<String, Object> request) {

        String membershipType =
                String.valueOf(request.get("membershipType"));

        int months;

        try {
            months = Integer.parseInt(
                    String.valueOf(request.get("months")));
        } catch (Exception e) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Invalid number of months"
            );
        }

        if (!membershipPrices.containsKey(membershipType)) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Invalid membership type"
            );
        }

        if (months < 1 || months > 120) {
            throw new ResponseStatusException(
                    HttpStatus.BAD_REQUEST,
                    "Months must be between 1 and 120"
            );
        }

        double monthlyFee = membershipPrices.get(membershipType);
        double totalFee = monthlyFee * months;

        return Map.of(
                "membershipType", membershipType,
                "months", months,
                "monthlyFee", monthlyFee,
                "totalFee", totalFee
        );
    }
}
