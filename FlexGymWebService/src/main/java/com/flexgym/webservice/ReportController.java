
package com.flexgym.webservice;

import org.springframework.web.bind.annotation.*;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/reports")
@CrossOrigin(origins = "*")
public class ReportController {

    private final MemberRepository memberRepository;
    private final MembershipRepository membershipRepository;
    private final TransactionRepository transactionRepository;

    public ReportController(
            MemberRepository memberRepository,
            MembershipRepository membershipRepository,
            TransactionRepository transactionRepository) {

        this.memberRepository = memberRepository;
        this.membershipRepository = membershipRepository;
        this.transactionRepository = transactionRepository;
    }

    // GET: View gym reports
    @GetMapping("/summary")
    public Map<String, Object> getReportSummary() {

        Map<String, Object> report = new HashMap<>();

        report.put("totalMembers", memberRepository.count());
        report.put("totalMemberships", membershipRepository.count());
        report.put("totalTransactions", transactionRepository.count());

        double totalRevenue = membershipRepository.findAll()
                .stream()
                .mapToDouble(Membership::getTotalFee)
                .sum();

        report.put("totalRevenue", totalRevenue);

        return report;
    }
}
