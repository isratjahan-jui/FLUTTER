package com.MHM.MultiHotelManagement.serviceimplement;

import com.MHM.MultiHotelManagement.dto.mapper.CouponMapper;
import com.MHM.MultiHotelManagement.dto.request.CouponRequestDTO;
import com.MHM.MultiHotelManagement.dto.response.CouponResponseDTO;
import com.MHM.MultiHotelManagement.entity.Coupon;
import com.MHM.MultiHotelManagement.entity.Hotel;
import com.MHM.MultiHotelManagement.exception.ResourceNotFoundException;
import com.MHM.MultiHotelManagement.repository.CouponRepository;
import com.MHM.MultiHotelManagement.repository.HotelRepository;
import com.MHM.MultiHotelManagement.service.CouponService;
import com.MHM.MultiHotelManagement.service.NotificationService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class CouponServiceImpl implements CouponService {

    private final CouponRepository couponRepository;
    private final HotelRepository hotelRepository;
    private final NotificationService notificationService;

    @Override
    @Transactional
    public CouponResponseDTO createCoupon(CouponRequestDTO dto) {
        Hotel hotel = hotelRepository.findById(dto.getHotelId())
                .orElseThrow(() -> new ResourceNotFoundException("Hotel not found"));

        Coupon coupon = new Coupon();
        coupon.setCode(dto.getCode());
        coupon.setDiscountPercent(dto.getDiscountPercent());
        coupon.setDiscountAmount(dto.getDiscountAmount());
        coupon.setValidFrom(dto.getValidFrom());
        coupon.setValidUntil(dto.getValidUntil());
        coupon.setUsageLimit(dto.getUsageLimit());
        coupon.setUsedCount(0);
        coupon.setHotel(hotel);
        coupon.setActive(true);

        Coupon saved = couponRepository.save(coupon);

        // Send promotional notification to all customers
        try {
            String discountText = dto.getDiscountPercent() != null && dto.getDiscountPercent() > 0
                    ? dto.getDiscountPercent() + "% off"
                    : "৳" + dto.getDiscountAmount() + " off";
            String message = "New coupon available at " + hotel.getHotelName() + "! Use code " + dto.getCode()
                    + " for " + discountText + ". Valid until " + dto.getValidUntil();
            notificationService.sendPromotionalNotification(message, dto.getHotelId());
        } catch (Exception ignored) {}

        return CouponMapper.toDTO(saved);
    }

    @Override
    @Transactional
    public CouponResponseDTO updateCoupon(Long id, CouponRequestDTO dto) {
        Coupon coupon = couponRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Coupon not found"));

        Hotel hotel = hotelRepository.findById(dto.getHotelId())
                .orElseThrow(() -> new ResourceNotFoundException("Hotel not found"));

        coupon.setCode(dto.getCode());
        coupon.setDiscountPercent(dto.getDiscountPercent());
        coupon.setDiscountAmount(dto.getDiscountAmount());
        coupon.setValidFrom(dto.getValidFrom());
        coupon.setValidUntil(dto.getValidUntil());
        if (dto.getUsageLimit() != null) {
            coupon.setUsageLimit(dto.getUsageLimit());
        }
        coupon.setHotel(hotel);

        Coupon saved = couponRepository.save(coupon);
        return CouponMapper.toDTO(saved);
    }

    @Override
    @Transactional
    public void deleteCoupon(Long id) {
        Coupon coupon = couponRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Coupon not found"));
        couponRepository.delete(coupon);
    }

    @Override
    @Transactional
    public void deactivateCoupon(Long id) {
        Coupon coupon = couponRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Coupon not found"));
        coupon.setActive(false);
        couponRepository.save(coupon);
    }

    @Override
    @Transactional
    public void activateCoupon(Long id) {
        Coupon coupon = couponRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Coupon not found"));
        coupon.setActive(true);
        couponRepository.save(coupon);
    }

    @Override
    @Transactional(readOnly = true)
    public CouponResponseDTO getCouponByCode(String code) {
        Coupon coupon = couponRepository.findValidByCode(code, LocalDateTime.now());
        if (coupon == null) throw new ResourceNotFoundException("Coupon not found, inactive, or expired");
        return CouponMapper.toDTO(coupon);
    }

    @Override
    @Transactional(readOnly = true)
    public CouponResponseDTO getCouponByCodeAndHotel(String code, Long hotelId) {
        Coupon coupon = couponRepository.findValidByCodeAndHotel_Id(code, hotelId, LocalDateTime.now());
        if (coupon == null) throw new ResourceNotFoundException("Coupon not found, inactive, expired, or not valid for this hotel");
        return CouponMapper.toDTO(coupon);
    }

    @Override
    @Transactional
    public void redeemCoupon(String code, Long hotelId) {
        Coupon coupon = couponRepository.findValidByCodeAndHotel_Id(code, hotelId, LocalDateTime.now());
        if (coupon == null) throw new ResourceNotFoundException("Coupon not found, inactive, expired, or not valid for this hotel");
        coupon.setUsedCount((coupon.getUsedCount() != null ? coupon.getUsedCount() : 0) + 1);
        couponRepository.save(coupon);
    }

    @Override
    @Transactional(readOnly = true)
    public List<CouponResponseDTO> getAllActiveCoupons() {
        return couponRepository.findAllActiveWithHotel()
                .stream()
                .map(CouponMapper::toDTO)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<CouponResponseDTO> getCouponsByHotel(Long hotelId) {
        return couponRepository.findByHotel_Id(hotelId)
                .stream()
                .map(CouponMapper::toDTO)
                .collect(Collectors.toList());
    }
}
