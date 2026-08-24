package com.MHM.MultiHotelManagement.service;



import com.MHM.MultiHotelManagement.dto.request.CouponRequestDTO;
import com.MHM.MultiHotelManagement.dto.response.CouponResponseDTO;

import java.util.List;

public interface CouponService {
    CouponResponseDTO createCoupon(CouponRequestDTO dto);
    CouponResponseDTO updateCoupon(Long id, CouponRequestDTO dto);
    void deleteCoupon(Long id);
    void deactivateCoupon(Long id);
    void activateCoupon(Long id);
    CouponResponseDTO getCouponByCode(String code);
    CouponResponseDTO getCouponByCodeAndHotel(String code, Long hotelId);
    void redeemCoupon(String code, Long hotelId);
    List<CouponResponseDTO> getAllActiveCoupons();
    List<CouponResponseDTO> getCouponsByHotel(Long hotelId);
}
