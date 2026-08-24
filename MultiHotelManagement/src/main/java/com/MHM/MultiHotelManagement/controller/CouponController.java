package com.MHM.MultiHotelManagement.controller;

import com.MHM.MultiHotelManagement.dto.request.CouponRequestDTO;
import com.MHM.MultiHotelManagement.dto.response.CouponResponseDTO;
import com.MHM.MultiHotelManagement.service.CouponService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/coupons")
@RequiredArgsConstructor
public class CouponController {

    private final CouponService couponService;

    @PostMapping
    public ResponseEntity<CouponResponseDTO> create(@RequestBody CouponRequestDTO dto) {
        return ResponseEntity.status(HttpStatus.CREATED).body(couponService.createCoupon(dto));
    }

    @PutMapping("/{id}")
    public ResponseEntity<CouponResponseDTO> update(@PathVariable Long id, @RequestBody CouponRequestDTO dto) {
        return ResponseEntity.ok(couponService.updateCoupon(id, dto));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        couponService.deleteCoupon(id);
        return ResponseEntity.noContent().build();
    }

    @PutMapping("/{id}/deactivate")
    public ResponseEntity<Void> deactivate(@PathVariable Long id) {
        couponService.deactivateCoupon(id);
        return ResponseEntity.noContent().build();
    }

    @PutMapping("/{id}/activate")
    public ResponseEntity<Void> activate(@PathVariable Long id) {
        couponService.activateCoupon(id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/code/{code}")
    public ResponseEntity<CouponResponseDTO> getByCode(@PathVariable String code) {
        return ResponseEntity.ok(couponService.getCouponByCode(code));
    }

    @GetMapping("/code/{code}/hotel/{hotelId}")
    public ResponseEntity<CouponResponseDTO> getByCodeAndHotel(@PathVariable String code, @PathVariable Long hotelId) {
        return ResponseEntity.ok(couponService.getCouponByCodeAndHotel(code, hotelId));
    }

    @PostMapping("/code/{code}/hotel/{hotelId}/redeem")
    public ResponseEntity<Void> redeem(@PathVariable String code, @PathVariable Long hotelId) {
        couponService.redeemCoupon(code, hotelId);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/active")
    public ResponseEntity<List<CouponResponseDTO>> getAllActive() {
        return ResponseEntity.ok(couponService.getAllActiveCoupons());
    }

    @GetMapping("/hotel/{hotelId}")
    public ResponseEntity<List<CouponResponseDTO>> getByHotel(@PathVariable Long hotelId) {
        return ResponseEntity.ok(couponService.getCouponsByHotel(hotelId));
    }
}
