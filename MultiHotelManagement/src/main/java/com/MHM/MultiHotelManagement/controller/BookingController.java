package com.MHM.MultiHotelManagement.controller;

import com.MHM.MultiHotelManagement.dto.request.BookingRequestDTO;
import com.MHM.MultiHotelManagement.dto.response.BookingResponseDTO;
import com.MHM.MultiHotelManagement.dto.response.CheckInCheckOutResponseDTO;
import org.springframework.security.access.prepost.PreAuthorize;
import com.MHM.MultiHotelManagement.service.BookingService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("/api/bookings")
public class BookingController {

    private final BookingService bookingService;

    public BookingController(BookingService bookingService) {
        this.bookingService = bookingService;
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('CUSTOMER', 'ADMIN')")
    public ResponseEntity<BookingResponseDTO> create(@Valid @RequestBody BookingRequestDTO dto) {
        return ResponseEntity.status(HttpStatus.CREATED).body(bookingService.createBooking(dto));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'HOTEL_OWNER')")
    public ResponseEntity<BookingResponseDTO> update(@PathVariable Long id,
                                                     @Valid @RequestBody BookingRequestDTO dto) {
        return ResponseEntity.ok(bookingService.updateBooking(id, dto));
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'CUSTOMER', 'HOTEL_OWNER')")
    public ResponseEntity<BookingResponseDTO> getById(@PathVariable Long id) {
        return ResponseEntity.ok(bookingService.getBookingById(id));
    }

    @GetMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<List<BookingResponseDTO>> getAll() {
        return ResponseEntity.ok(bookingService.getAllBookings());
    }

    @GetMapping("/customer/{customerId}")
    @PreAuthorize("hasAnyRole('ADMIN', 'CUSTOMER')")
    public ResponseEntity<List<BookingResponseDTO>> getByCustomer(@PathVariable Long customerId) {
        return ResponseEntity.ok(bookingService.getBookingsByCustomer(customerId));
    }

    @GetMapping("/hotel/{hotelId}")
    @PreAuthorize("hasAnyRole('ADMIN', 'HOTEL_OWNER', 'CUSTOMER')")
    public ResponseEntity<List<BookingResponseDTO>> getByHotel(@PathVariable Long hotelId) {
        return ResponseEntity.ok(bookingService.getBookingsByHotel(hotelId));
    }

    @GetMapping("/room/{roomId}")
    @PreAuthorize("hasAnyRole('ADMIN', 'HOTEL_OWNER')")
    public ResponseEntity<List<BookingResponseDTO>> getByRoom(@PathVariable Long roomId) {
        return ResponseEntity.ok(bookingService.getBookingsByRoom(roomId));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<String> delete(@PathVariable Long id) {
        bookingService.deleteBooking(id);
        return ResponseEntity.ok("Booking deleted successfully");
    }

    @PostMapping("/{id}/food-items")
    @PreAuthorize("hasAnyRole('ADMIN', 'CUSTOMER', 'HOTEL_OWNER')")
    public ResponseEntity<BookingResponseDTO> addFoodItems(@PathVariable Long id,
                                                           @RequestBody List<Long> foodItemIds) {
        return ResponseEntity.status(HttpStatus.CREATED).body(bookingService.addFoodItemsToBooking(id, foodItemIds));
    }

    @PutMapping("/{id}/food-items/cancel")
    @PreAuthorize("hasAnyRole('ADMIN', 'CUSTOMER', 'HOTEL_OWNER')")
    public ResponseEntity<BookingResponseDTO> cancelFoodItems(@PathVariable Long id) {
        return ResponseEntity.ok(bookingService.cancelFoodItemsFromBooking(id));
    }

    @PatchMapping("/{id}/status")
    @PreAuthorize("hasAnyRole('ADMIN', 'HOTEL_OWNER')")
    public ResponseEntity<BookingResponseDTO> updateStatus(
            @PathVariable Long id,
            @RequestParam String status) {
        return ResponseEntity.ok(bookingService.updateBookingStatus(id, status));
    }

    @PostMapping(value = "/{id}/online-checkin", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @PreAuthorize("hasAnyRole('ADMIN', 'CUSTOMER')")
    public ResponseEntity<BookingResponseDTO> onlineCheckIn(
            @PathVariable Long id,
            @RequestPart(value = "idImage", required = false) MultipartFile idImage) {
        return ResponseEntity.ok(bookingService.onlineCheckIn(id, idImage));
    }

    @PostMapping("/{id}/express-checkout")
    @PreAuthorize("hasAnyRole('ADMIN', 'CUSTOMER')")
    public ResponseEntity<BookingResponseDTO> expressCheckOut(@PathVariable Long id) {
        return ResponseEntity.ok(bookingService.expressCheckOut(id));
    }

    @GetMapping("/owner/{ownerId}")
    @PreAuthorize("hasAnyRole('ADMIN', 'HOTEL_OWNER')")
    public ResponseEntity<List<BookingResponseDTO>> getByOwner(@PathVariable Long ownerId) {
        return ResponseEntity.ok(bookingService.getBookingsByOwner(ownerId));
    }

    @PostMapping("/{id}/no-show")
    @PreAuthorize("hasAnyRole('ADMIN', 'HOTEL_OWNER')")
    public ResponseEntity<BookingResponseDTO> markNoShow(@PathVariable Long id) {
        return ResponseEntity.ok(bookingService.markNoShow(id));
    }

    @PatchMapping("/{id}/extra-charges")
    @PreAuthorize("hasAnyRole('ADMIN', 'HOTEL_OWNER')")
    public ResponseEntity<BookingResponseDTO> addExtraCharges(
            @PathVariable Long id,
            @RequestParam double amount,
            @RequestParam(required = false) String note) {
        return ResponseEntity.ok(bookingService.addExtraCharges(id, amount, note));
    }

    @PostMapping("/{id}/cancel")
    @PreAuthorize("hasAnyRole('ADMIN', 'CUSTOMER')")
    public ResponseEntity<BookingResponseDTO> cancelBooking(@PathVariable Long id) {
        return ResponseEntity.ok(bookingService.cancelBooking(id));
    }

    @PostMapping("/{id}/rebook")
    @PreAuthorize("hasAnyRole('ADMIN', 'CUSTOMER')")
    public ResponseEntity<BookingResponseDTO> rebook(
            @PathVariable Long id,
            @RequestBody BookingRequestDTO dto) {
        return ResponseEntity.ok(bookingService.rebook(id, dto));
    }

    @GetMapping("/checkin-checkout")
    @PreAuthorize("hasAnyRole('CUSTOMER', 'ADMIN')")
    public ResponseEntity<List<CheckInCheckOutResponseDTO>> getCheckInCheckOut(
            @RequestParam(required = false) Long customerId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return ResponseEntity.ok(bookingService.getCheckInCheckOutDetails(customerId, page, size));
    }
}
