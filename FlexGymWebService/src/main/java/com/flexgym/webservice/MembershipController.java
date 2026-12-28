
package com.flexgym.webservice;

import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/memberships")
@CrossOrigin(origins = "*")
public class MembershipController {

    private final MembershipRepository repository;

    public MembershipController(MembershipRepository repository) {
        this.repository = repository;
    }

    // GET: View all memberships
    @GetMapping
    public List<Membership> getAllMemberships() {
        return repository.findAll();
    }

    // POST: Add membership
    @PostMapping
    public Membership addMembership(@RequestBody Membership membership) {
        return repository.save(membership);
    }

    // PUT: Update membership
    @PutMapping("/{id}")
    public Membership updateMembership(
            @PathVariable Long id,
            @RequestBody Membership updatedMembership) {

        Membership membership = repository.findById(id)
                .orElseThrow(() -> new RuntimeException("Membership not found"));

        membership.setMemberName(updatedMembership.getMemberName());
        membership.setMembershipType(updatedMembership.getMembershipType());
        membership.setMonths(updatedMembership.getMonths());
        membership.setMonthlyFee(updatedMembership.getMonthlyFee());
        membership.setTotalFee(updatedMembership.getTotalFee());

        return repository.save(membership);
    }

    // DELETE: Delete membership
    @DeleteMapping("/{id}")
    public String deleteMembership(@PathVariable Long id) {

        repository.deleteById(id);

        return "Membership deleted successfully";
    }
}
