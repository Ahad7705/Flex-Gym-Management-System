
package com.flexgym.webservice;

import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/transactions")
@CrossOrigin(origins = "*")
public class TransactionController {

    private final TransactionRepository repository;

    public TransactionController(TransactionRepository repository) {
        this.repository = repository;
    }

    // GET: View all transactions
    @GetMapping
    public List<Transaction> getAllTransactions() {
        return repository.findAll();
    }

    // POST: Add transaction
    @PostMapping
    public Transaction addTransaction(@RequestBody Transaction transaction) {
        return repository.save(transaction);
    }

    // PUT: Update transaction
    @PutMapping("/{id}")
    public Transaction updateTransaction(
            @PathVariable Long id,
            @RequestBody Transaction updatedTransaction) {

        Transaction transaction = repository.findById(id)
                .orElseThrow(() -> new RuntimeException("Transaction not found"));

        transaction.setMemberName(updatedTransaction.getMemberName());
        transaction.setAmount(updatedTransaction.getAmount());
        transaction.setPaymentMethod(updatedTransaction.getPaymentMethod());
        transaction.setTransactionDate(updatedTransaction.getTransactionDate());

        return repository.save(transaction);
    }

    // DELETE: Delete transaction
    @DeleteMapping("/{id}")
    public String deleteTransaction(@PathVariable Long id) {

        repository.deleteById(id);

        return "Transaction deleted successfully";
    }
}
