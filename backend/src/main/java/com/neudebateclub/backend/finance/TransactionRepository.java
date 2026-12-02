package com.neudebateclub.backend.finance;

import org.springframework.data.jpa.repository.EntityGraph;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface TransactionRepository extends JpaRepository<Transaction, UUID> {

    @EntityGraph(attributePaths = {"event", "createdBy", "member"})
    List<Transaction> findAllByOrderByTransactionDateDescCreatedAtDesc();

    @EntityGraph(attributePaths = {"event", "createdBy", "member"})
    List<Transaction> findAllByEventIsNotNullOrderByTransactionDateDescCreatedAtDesc();

    @EntityGraph(attributePaths = {"event", "createdBy", "member"})
    List<Transaction> findAllByMemberIdOrderByTransactionDateDescCreatedAtDesc(UUID memberId);

    // Khoá dòng (SELECT ... FOR UPDATE): tạo link, webhook, refresh, thu tay, xoá chạy lần lượt trên cùng khoản,
    // không thì hai request cùng lúc tạo hai link PayOS hoặc ghi nhận một khoản hai lần.
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    Optional<Transaction> findWithLockById(UUID id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @EntityGraph(attributePaths = {"createdBy", "member"})
    Optional<Transaction> findByPayosOrderCode(Long payosOrderCode);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    List<Transaction> findAllByPaidFalseAndPayosOrderCodeIsNotNull();

    @Query(value = "SELECT nextval('payos_order_code_seq')", nativeQuery = true)
    long nextPayosOrderCode();
}
