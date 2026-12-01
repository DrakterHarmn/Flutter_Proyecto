const {test} = require('node:test');
const assert = require('node:assert/strict');
const {businessDay,daysBetween,validateRequest,reserveSlots,releaseSlots,unitKey} = require('../domain.cjs');
const fleet = require('../verified_fleet.json');
const now = Date.parse('2026-10-29T12:00:00Z');
function row(id='fleet-pmt-africa-twin',days=4) {
 const model=fleet.vehicles.find(v=>v.id===id),branch=fleet.branches.find(b=>b.kinds.includes(model.kind));
 const rate=(model.tiers||[]).filter(t=>days>=t[0]).at(-1)?.[1] ?? model.dailyRate;
 const start=Date.parse('2026-11-01T00:00:00Z')/1000;
 return {id:'test',vehicle_id:id,company_id:branch.id,status:'request_pending',quote_context:JSON.stringify({companyId:branch.companyId,branchId:branch.id}),start_date:start,end_date:start+days*86400,days,daily_rate_cents:rate*100,insurance_cents:0,service_fee_cents:0,total_cents:rate*100*days,currency:model.currency,customer_name:'Cliente demo',country:'Perú',payment_method:'cash',approval_data:JSON.stringify({acceptedAt:'2026-10-29T10:00:00Z',totalCents:rate*100*days,termsVersion:'request-review-v1'})};
}
test('all published models validate against canonical prices, including USD tiers',()=>{
 for(const model of fleet.vehicles) for(const days of [1,4,7,14]) {
   const r=row(model.id,days), result=validateRequest(r,fleet,now);
   assert.equal(result.totalCents,r.total_cents);assert.equal(result.currency,model.currency);
 }
 assert.equal(validateRequest(row(),fleet,now).totalCents,68000);
});
test('tampered amounts, branches, payment, approval and past dates fail',()=>{
 for(const patch of [{total_cents:1},{daily_rate_cents:1},{currency:'PEN'},{company_id:'wrong'},{payment_method:'fake'},{approval_data:'{}'},{start_date:1},{insurance_cents:99},{days:99}]) assert.throws(()=>validateRequest({...row(),...patch},fleet,now));
});
test('overlapping reservations are rejected and adjacent dates allowed',()=>{
 const slots=reserveSlots({},'first','2026-11-01','2026-11-03',now);
 assert.throws(()=>reserveSlots({slots},'second','2026-11-02','2026-11-04',now));
 assert.doesNotThrow(()=>reserveSlots({slots},'second','2026-11-03','2026-11-04',now));
 assert.deepEqual(releaseSlots(slots,'first'),{});
 assert.deepEqual(reserveSlots({slots},'first','2026-11-01','2026-11-03',now),slots);
});
test('invalid calendar dates and duplicate unit identifiers are handled',()=>{
 assert.throws(()=>daysBetween('2026-02-30','2026-03-05'));
 assert.throws(()=>daysBetween('2026-01-01','2027-01-01'));
 assert.equal(unitKey('company',' abc123 '),unitKey('company','ABC123'));
 assert.notEqual(unitKey('a','ABC123'),unitKey('b','ABC123'));
});

test('business calendar uses Peru even after UTC midnight',()=>{assert.equal(businessDay(Date.parse('2026-10-30T02:00:00Z')),'2026-10-29');});

test('rental length boundaries: 0 and 91 days are rejected, 1 and 90 accepted',()=>{
 assert.throws(()=>daysBetween('2026-12-01','2026-12-01'),/entre 1 y 90/); // 0 días
 assert.throws(()=>daysBetween('2026-12-01','2027-03-02'),/entre 1 y 90/); // 91 días
 assert.equal(daysBetween('2026-12-01','2026-12-02').length,1);           // 1 día
 assert.equal(daysBetween('2026-12-01','2027-03-01').length,90);          // 90 días
});
