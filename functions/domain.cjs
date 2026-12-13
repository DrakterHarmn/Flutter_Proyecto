const crypto = require('node:crypto');
class DomainError extends Error { constructor(message) { super(message); this.name = 'DomainError'; } }
function businessDay(now = Date.now()) {
 const parts = Object.fromEntries(new Intl.DateTimeFormat('en-CA', {timeZone:'America/Lima',year:'numeric',month:'2-digit',day:'2-digit'}).formatToParts(new Date(now)).map(p=>[p.type,p.value]));
 return parts.year+'-'+parts.month+'-'+parts.day;
}
function daysBetween(start, end) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(start) || !/^\d{4}-\d{2}-\d{2}$/.test(end)) throw new DomainError('Fechas inválidas.');
  const a = new Date(start+'T00:00:00Z'), b = new Date(end+'T00:00:00Z');
  if (!Number.isFinite(+a) || !Number.isFinite(+b) || a.toISOString().slice(0,10) !== start || b.toISOString().slice(0,10) !== end) throw new DomainError('Fechas inválidas.');
  const count = (+b - +a)/86400000;
  if (!Number.isInteger(count) || count < 1 || count > 90) throw new DomainError('El alquiler debe durar entre 1 y 90 días.');
  return Array.from({length:count}, (_,i) => new Date(+a+i*86400000).toISOString().slice(0,10));
}
function validateRequest(row, fleet, now = Date.now()) {
  const model = fleet.vehicles.find(v => v.id === row.vehicle_id);
  if (!model || row.status !== 'request_pending') throw new DomainError('La solicitud no está disponible para enviar.');
  const branch = fleet.branches.find(b => b.kinds.includes(model.kind));
  const context = JSON.parse(row.quote_context || '{}');
  if (row.company_id !== branch.id || context.branchId !== branch.id || context.companyId !== branch.companyId) throw new DomainError('La sede no corresponde al vehículo.');
  // Raw Drift dates are seconds from epoch. Preserve the app's date-only convention.
  const startDay = new Date(row.start_date*1000).toISOString().slice(0,10);
  const endDay = new Date(row.end_date*1000).toISOString().slice(0,10);
  const days = daysBetween(startDay, endDay);
  if (startDay < businessDay(now)) throw new DomainError('Selecciona fechas futuras.');
  let rate = model.dailyRate;
  for (const tier of model.tiers || []) {
    const min = tier.minDays ?? tier[0], value = tier.dailyRate ?? tier[1];
    if (days.length >= min) rate = value;
  }
  const total = Math.round(rate*100)*days.length;
  const approval = JSON.parse(row.approval_data || '{}');
  const acceptedTime = Date.parse(approval.acceptedAt);
  if (!['request-review-v1','request-review-v2'].includes(approval.termsVersion) || !Number.isFinite(acceptedTime) || acceptedTime > now+60000 || approval.totalCents !== total || row.total_cents !== total || row.daily_rate_cents !== Math.round(rate*100) || row.days !== days.length || row.currency !== model.currency || row.insurance_cents !== 0 || row.service_fee_cents !== 0) throw new DomainError('El importe o las condiciones cambiaron. Revisa y acepta una nueva solicitud.');
  if (typeof row.customer_name !== 'string' || row.customer_name.length < 2 || row.customer_name.length > 100 || typeof row.country !== 'string' || row.country.length > 80) throw new DomainError('Datos del cliente inválidos.');
  if (!['visa','yape','plin','cash'].includes(row.payment_method)) throw new DomainError('Selecciona una forma de pago.');
  return {vehicleId:model.id, vehicleName:model.name, companyId:branch.companyId, branchId:branch.id, branchName:branch.name, customerName:row.customer_name, country:row.country, startDay, endDay, totalCents:total, currency:model.currency, paymentMethod:row.payment_method, approval};
}
function reserveSlots(unit, requestId, start, end, now = Date.now()) {
  const days = daysBetween(start,end);
  const today = businessDay(now);
  const slots = Object.fromEntries(Object.entries(unit.slots || {}).filter(([day]) => day >= today));
  for (const day of days) if (slots[day] && slots[day] !== requestId) throw new DomainError('La unidad ya está reservada en esas fechas.');
  for (const day of days) slots[day] = requestId;
  return slots;
}
function releaseSlots(slots, requestId) { return Object.fromEntries(Object.entries(slots || {}).filter(([,id]) => id !== requestId)); }
function unitKey(companyId,label) { return crypto.createHash('sha256').update(companyId+'|'+label.trim().toUpperCase()).digest('hex'); }
module.exports = {businessDay, DomainError, daysBetween, validateRequest, reserveSlots, releaseSlots, unitKey};
