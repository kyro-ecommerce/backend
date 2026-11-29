package com.kyro.catalog;

import jakarta.persistence.LockModeType;
import java.util.Optional;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;

public interface ProductVariantRepository extends JpaRepository<ProductVariant, Long> {
  record InventorySummary(long totalStock, long totalInventoryValue, long inStockProducts) {}

  @Lock(LockModeType.PESSIMISTIC_WRITE)
  @Query("select v from ProductVariant v where v.id=:id")
  Optional<ProductVariant> findByIdWithLock(@Param("id") Long id);

  @Query(
      "select new com.kyro.catalog.ProductVariantRepository$InventorySummary("
          + "coalesce(sum(v.stock), 0L), "
          + "coalesce(sum(v.price * v.stock), 0L), "
          + "count(distinct case when v.stock > 0 then v.product.id end)) "
          + "from ProductVariant v where v.active = true")
  InventorySummary summarizeActiveInventory();
}
