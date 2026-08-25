package com.MHM.MultiHotelManagement.controller;

import com.MHM.MultiHotelManagement.entity.Payment;
import com.MHM.MultiHotelManagement.enums.PaymentStatus;
import com.MHM.MultiHotelManagement.repository.PaymentRepository;
import com.MHM.MultiHotelManagement.service.CommissionService;
import com.MHM.MultiHotelManagement.service.WalletService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
public class AdminBackfillController {

    private final PaymentRepository paymentRepository;
    private final CommissionService commissionService;
    private final WalletService walletService;

    @PostMapping("/backfill-wallets")
    @PreAuthorize("hasRole('ADMIN')")
    @Transactional
    public ResponseEntity<Map<String, Object>> backfill() {
        var all = paymentRepository.findAll();
        var affected = all.stream()
                .filter(p -> p.getStatus() == PaymentStatus.PAID && !Boolean.TRUE.equals(p.getOwnerWalletCredited()))
                .toList();
        int credited = 0;
        for (Payment p : affected) {
            try {
                var c = commissionService.getByPaymentId(p.getId());
                if (c == null || c.getHotelOwnerEarnings() == null
                        || c.getHotelOwnerEarnings().compareTo(BigDecimal.ZERO) <= 0) continue;
                var b = p.getBooking();
                if (b == null || b.getHotel() == null || b.getHotel().getOwner() == null
                        || b.getHotel().getOwner().getUser() == null) continue;
                Long ownerUserId = b.getHotel().getOwner().getUser().getId();
                walletService.credit(ownerUserId, c.getHotelOwnerEarnings(),
                        "Backfill Booking #" + b.getId() + " (Payment #" + p.getId() + ")", b.getId());
                p.setOwnerWalletCredited(true);
                paymentRepository.save(p);
                credited++;
            } catch (Exception ignored) {}
        }
        Map<String, Object> res = new HashMap<>();
        res.put("found", affected.size());
        res.put("credited", credited);
        return ResponseEntity.ok(res);
    }
}
