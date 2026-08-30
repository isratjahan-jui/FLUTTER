package com.MHM.MultiHotelManagement.controller;

import com.MHM.MultiHotelManagement.entity.Customer;
import com.MHM.MultiHotelManagement.entity.HotelOwner;
import com.MHM.MultiHotelManagement.entity.User;
import com.MHM.MultiHotelManagement.exception.BadRequestException;
import com.MHM.MultiHotelManagement.repository.CustomerRepository;
import com.MHM.MultiHotelManagement.repository.HotelOwnerRepository;
import com.MHM.MultiHotelManagement.repository.UserRepository;
import com.MHM.MultiHotelManagement.util.FileUploadUtil;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

/**
 * Authenticated profile update for the logged-in user (any role).
 * The user is resolved ONLY from the JWT — never from a request
 * parameter — so a caller cannot modify someone else's profile.
 */
@RestController
@RequestMapping("/api/users")
public class UserProfileController {

    private final UserRepository userRepository;
    private final CustomerRepository customerRepository;
    private final HotelOwnerRepository hotelOwnerRepository;

    @Value("${image.upload.dir:uploads}")
    private String uploadDir;

    public UserProfileController(UserRepository userRepository,
                                 CustomerRepository customerRepository,
                                 HotelOwnerRepository hotelOwnerRepository) {
        this.userRepository = userRepository;
        this.customerRepository = customerRepository;
        this.hotelOwnerRepository = hotelOwnerRepository;
    }

    @PostMapping("/profile/update")
    public ResponseEntity<Map<String, Object>> updateProfile(
            @RequestPart(value = "name", required = false) String name,
            @RequestPart(value = "phone", required = false) String phone,
            @RequestPart(value = "image", required = false) MultipartFile image,
            Authentication authentication) {

        if (authentication == null || authentication.getName() == null) {
            throw new BadRequestException("Unauthenticated");
        }
        User user = userRepository.findByEmail(authentication.getName())
                .orElseThrow(() -> new BadRequestException("User not found"));

        if (name != null && !name.isBlank()) {
            user.setName(name.trim());
        }
        if (phone != null && !phone.isBlank()) {
            user.setPhone(phone.trim());
        }
        if (image != null && !image.isEmpty()) {
            user.setImage(storeImage(image, user.getEmail()));
        }
        User savedUser = userRepository.save(user);

        // Keep the role-specific profile row in sync with the new name/phone
        if (savedUser.getRole() != null) {
            switch (savedUser.getRole()) {
                case CUSTOMER -> customerRepository.findCustomerByUser_Id(savedUser.getId())
                        .ifPresent(c -> {
                            c.setCustomerName(savedUser.getName());
                            c.setPhone(savedUser.getPhone());
                            customerRepository.save(c);
                        });
                case HOTEL_OWNER -> hotelOwnerRepository.findByUser_IdWithUser(savedUser.getId())
                        .ifPresent(o -> {
                            o.setName(savedUser.getName());
                            o.setPhone(savedUser.getPhone());
                            hotelOwnerRepository.save(o);
                        });
                default -> { /* ADMIN has no extra profile row */ }
            }
        }

        Map<String, Object> body = new HashMap<>();
        body.put("id", savedUser.getId());
        body.put("name", savedUser.getName());
        body.put("email", savedUser.getEmail());
        body.put("phone", savedUser.getPhone());
        body.put("role", savedUser.getRole() != null ? savedUser.getRole().name() : null);
        body.put("image", savedUser.getImage());
        return ResponseEntity.ok(body);
    }

    private String storeImage(MultipartFile file, String email) {
        String ext = FileUploadUtil.safeExtension(file.getOriginalFilename());
        String safeName = FileUploadUtil.sanitizeBaseName(email, "user");
        try {
            Path path = Paths.get(uploadDir, "users");
            if (!Files.exists(path)) {
                Files.createDirectories(path);
            }
            String fileName = safeName + "_" + UUID.randomUUID() + ext;
            Files.copy(file.getInputStream(), path.resolve(fileName));
            return fileName;
        } catch (Exception e) {
            throw new BadRequestException("Image upload failed: " + e.getMessage());
        }
    }
}
