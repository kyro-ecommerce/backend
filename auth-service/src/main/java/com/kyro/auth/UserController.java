package com.kyro.auth;

import com.kyro.auth.dto.AddAddressRequest;
import com.kyro.auth.dto.AddressDTO;
import com.kyro.auth.dto.UpdateUserRequest;
import com.kyro.auth.dto.UserProfileResponse;
import com.kyro.exceptions.DomainException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("${api.prefix}/users")
public class UserController {
  private static final org.slf4j.Logger log =
      org.slf4j.LoggerFactory.getLogger(UserController.class);
  private final UserService userService;
  private final UserRepository userRepository;

  public UserController(UserService userService, UserRepository userRepository) {
    this.userService = userService;
    this.userRepository = userRepository;
  }

  @PatchMapping("/me")
  public ResponseEntity<Map<String, String>> updateUser(
      @RequestBody UpdateUserRequest request, @RequestHeader("Authorization") String jwt) {
    Authentication auth = SecurityContextHolder.getContext().getAuthentication();
    if (auth == null || auth.getName() == null) {
      throw new DomainException(HttpStatus.UNAUTHORIZED, "Unauthorized");
    }

    User userTemp = userService.findUserByJwt(jwt);
    userService.updateUser(request, userTemp.getId());
    return ResponseEntity.ok(Map.of("message", "Update User Success!"));
  }

  @Transactional
  @GetMapping("/me")
  public ResponseEntity<UserProfileResponse> getUserProfile() {
    Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
    if (authentication == null || authentication.getName() == null) {
      log.error("Authentication failed - auth object is null or name is null");
      throw new DomainException(HttpStatus.UNAUTHORIZED, "Authentication failed");
    }

    String email = authentication.getName();
    log.info("Getting profile for user with email: {}", email);

    User user = userRepository.findByEmail(email);
    if (user == null) {
      log.error("User not found for email: {}", email);
      throw new DomainException(HttpStatus.NOT_FOUND, "User not found for email: " + email);
    }

    log.info("User found with ID: {}", user.getId());

    List<AddressDTO> addressDTOS = new ArrayList<>();
    if (user.getAddress() != null) {
      for (Address address : user.getAddress()) {
        if (address != null) {
          addressDTOS.add(new AddressDTO(address));
        }
      }
    }

    UserProfileResponse profileResponse = new UserProfileResponse();

    if (authentication.isAuthenticated()) {
      log.info("User is authenticated");
      profileResponse.setStatus(true);
    } else {
      log.warn("User is not authenticated");
      profileResponse.setStatus(false);
    }

    profileResponse.setId(user.getId());
    profileResponse.setEmail(user.getEmail());
    profileResponse.setFirstName(user.getFirstName());
    profileResponse.setLastName(user.getLastName());
    profileResponse.setMobile(user.getPhone());
    profileResponse.setRole(
        user.getRole() != null && user.getRole().getName() != null
            ? user.getRole().getName().name()
            : "UNKNOWN");
    profileResponse.setAddress(addressDTOS);
    profileResponse.setCreatedAt(user.getCreatedAt());
    profileResponse.setImageUrl(user.getImageUrl());
    profileResponse.setOauthProvider(user.getOauthProvider());

    log.info("Successfully retrieved profile for user: {}", email);
    return ResponseEntity.ok(profileResponse);
  }

  @Transactional
  @GetMapping("/me/addresses")
  public ResponseEntity<List<AddressDTO>> getUserAddress() {
    Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
    if (authentication == null || authentication.getName() == null) {
      throw new DomainException(HttpStatus.UNAUTHORIZED, "Authentication failed");
    }

    String email = authentication.getName();
    User user = userRepository.findByEmail(email);

    if (user == null) {
      throw new DomainException(HttpStatus.NOT_FOUND, "User not found for email: " + email);
    }

    List<AddressDTO> addressDTOS = new ArrayList<>();

    if (user.getAddress() != null) {
      for (Address a : user.getAddress()) {
        addressDTOS.add(new AddressDTO(a));
      }
    }

    return ResponseEntity.ok(addressDTOS);
  }

  @PostMapping("/me/addresses")
  public ResponseEntity<AddressDTO> addUserAddress(
      @RequestHeader("Authorization") String jwt, @RequestBody AddAddressRequest req) {
    Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
    if (authentication == null || authentication.getName() == null) {
      throw new DomainException(HttpStatus.UNAUTHORIZED, "Authentication failed");
    }
    String email = authentication.getName();
    AddressDTO createdAddress = userService.addUserAddress(email, req);
    return ResponseEntity.ok(createdAddress);
  }

  @PutMapping("/me/addresses/{addressId}")
  @Transactional
  public ResponseEntity<AddressDTO> updateAddress(
      @PathVariable("addressId") Long addressId,
      @RequestHeader("Authorization") String jwt,
      @RequestBody AddAddressRequest req) {
    Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
    if (authentication == null || authentication.getName() == null) {
      throw new DomainException(HttpStatus.UNAUTHORIZED, "Authentication failed");
    }
    String email = authentication.getName();
    AddressDTO updatedAddress = userService.updateAddress(addressId, req, email);
    return ResponseEntity.ok(updatedAddress);
  }

  @DeleteMapping("/me/addresses/{addressId}")
  @Transactional
  public ResponseEntity<Map<String, String>> deleteAddress(
      @PathVariable("addressId") Long addressId, @RequestHeader("Authorization") String jwt) {
    Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
    if (authentication == null || authentication.getName() == null) {
      throw new DomainException(HttpStatus.UNAUTHORIZED, "Authentication failed");
    }
    String email = authentication.getName();
    userService.deleteAddress(addressId, email);
    return ResponseEntity.ok(Map.of("message", "Address deleted successfully"));
  }
}
