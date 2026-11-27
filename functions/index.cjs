const {onCall,HttpsError} = require('firebase-functions/v2/https');
const {initializeApp} = require('firebase-admin/app');
const {getFirestore,FieldValue} = require('firebase-admin/firestore');
const domain = require('./domain.cjs');
const fleet = require('./verified_fleet.json');
initializeApp();
const db = getFirestore();
const options = {region:'us-central1', maxInstances:3, timeoutSeconds:30};
function uid(req) { if (!req.auth) throw new HttpsError('unauthenticated','Inicia sesión.'); return req.auth.uid; }
function key(value) { if (typeof value !== 'string' || value.length < 1 || value.length > 280 || value.includes('/')) throw new HttpsError('invalid-argument','Identificador inválido.'); return value; }
function assertMember(member, companyId) { if (!member?.active || member.companyId !== companyId) throw new HttpsError('permission-denied','No administras esta empresa.'); }
function safe(fn) { return async req => { try { return await fn(req); } catch(e) { if (e instanceof domain.DomainError) throw new HttpsError('failed-precondition',e.message); throw e; } }; }

exports.submitRentalRequest = onCall(options,safe(async req => {
  const ownerId = uid(req), id = key(req.data.reservationId);
  const ref = db.collection('business_requests').doc(ownerId+'_'+id);
  return db.runTransaction(async tx => {
    const [existing, account] = await Promise.all([tx.get(ref),tx.get(db.collection('account_data').doc(ownerId))]);
    if (existing.exists) return {id:ref.id,status:existing.data().status}; // Idempotent retries.
    if (!account.exists) throw new HttpsError('failed-precondition','Sincroniza tu solicitud antes de enviarla.');
    const copy = JSON.parse(account.data().payload);
    const row = copy.tables?.reservations?.find(r => r.id === id && r.owner_id === ownerId);
    if (!row) throw new HttpsError('not-found','No se encontró la solicitud de esta cuenta.');
    const booking = domain.validateRequest(row,fleet);
    const business = await tx.get(db.collection('business_settings').doc(booking.companyId));
    if (business.data()?.acceptingRequests !== true) throw new HttpsError('failed-precondition','Esta empresa aún no tiene un operador conectado. Coordina el alquiler directamente.');
    tx.create(ref,{...booking,ownerId,reservationId:id,status:'pending',paymentStatus:'unpaid',invoiceStatus:'not_issued',createdAt:FieldValue.serverTimestamp(),updatedAt:FieldValue.serverTimestamp()});
    return {id:ref.id,status:'pending'};
  });
}));

exports.saveRentalUnit = onCall(options,safe(async req => {
  const operatorId = uid(req), companyId = key(req.data.companyId), vehicleId = key(req.data.vehicleId);
  const label = req.data.label;
  if (typeof label !== 'string' || label.trim().length < 3 || label.length > 40 || typeof req.data.active !== 'boolean') throw new HttpsError('invalid-argument','Revisa los datos de la unidad.');
  const model = fleet.vehicles.find(v => v.id === vehicleId);
  const branch = model && fleet.branches.find(b => b.kinds.includes(model.kind));
  if (!branch || branch.companyId !== companyId) throw new HttpsError('failed-precondition','El modelo no pertenece al catálogo de esta empresa.');
  const ref = db.collection('business_units').doc(domain.unitKey(companyId,label));
  await db.runTransaction(async tx => {
    const [member,previous] = await Promise.all([tx.get(db.collection('business_members').doc(operatorId)),tx.get(ref)]);
    assertMember(member.data(),companyId);
    if (previous.exists && previous.data().vehicleId !== vehicleId) throw new HttpsError('failed-precondition','Ese código ya está asignado a otro modelo.');
    tx.set(ref,{companyId,branchId:branch.id,vehicleId,label:label.trim().toUpperCase(),active:req.data.active,slots:previous.data()?.slots || {},updatedAt:FieldValue.serverTimestamp()});
  });
  return {id:ref.id};
}));

exports.decideRentalRequest = onCall(options,safe(async req => {
  const operatorId = uid(req), action = req.data.action;
  const ref = db.collection('business_requests').doc(key(req.data.requestId));
  if (!['confirm','reject','complete'].includes(action)) throw new HttpsError('invalid-argument','Acción inválida.');
  await db.runTransaction(async tx => {
    const [request,member] = await Promise.all([tx.get(ref),tx.get(db.collection('business_members').doc(operatorId))]);
    if (!request.exists) throw new HttpsError('not-found','Solicitud inexistente.');
    const r = request.data(); assertMember(member.data(),r.companyId);
    const next = {status:action === 'confirm' ? 'confirmed' : action === 'reject' ? 'rejected' : 'completed',updatedAt:FieldValue.serverTimestamp(),decidedBy:operatorId};
    if (action === 'complete') {
      if (r.status !== 'confirmed' || r.endDay > domain.businessDay()) throw new HttpsError('failed-precondition','Solo puedes finalizar un alquiler confirmado cuando termine su periodo.');
    } else if (r.status !== 'pending') throw new HttpsError('failed-precondition','La solicitud ya fue atendida.');
    if (action === 'confirm') {
      if (r.startDay < domain.businessDay()) throw new HttpsError('failed-precondition','La fecha de inicio ya pasó.');
      const unitRef = db.collection('business_units').doc(key(req.data.unitId));
      const unit = await tx.get(unitRef); const u = unit.data();
      if (!u?.active || u.companyId !== r.companyId || u.vehicleId !== r.vehicleId || u.branchId !== r.branchId) throw new HttpsError('failed-precondition','La unidad no corresponde a esta solicitud.');
      const slots = domain.reserveSlots(u,ref.id,r.startDay,r.endDay);
      tx.update(unitRef,{slots,updatedAt:FieldValue.serverTimestamp()});
      next.unitId = unitRef.id; next.unitLabel = u.label;
    }
    tx.update(ref,next);
  });
  return {ok:true};
}));

exports.cancelRentalRequest = onCall(options,safe(async req => {
  const ownerId = uid(req), ref = db.collection('business_requests').doc(key(req.data.requestId));
  await db.runTransaction(async tx => {
    const request = await tx.get(ref);
    if (!request.exists) return;
    const r = request.data();
    if (r.ownerId !== ownerId) throw new HttpsError('permission-denied','La solicitud pertenece a otra cuenta.');
    if (r.status === 'cancelled') return;
    if (!['pending','confirmed'].includes(r.status)) throw new HttpsError('failed-precondition','La solicitud ya está cerrada.');
    if (r.paymentStatus === 'paid') throw new HttpsError('failed-precondition','Coordina el reembolso con la empresa antes de cancelar.');
    if (r.unitId) {
      const unitRef = db.collection('business_units').doc(r.unitId), unit = await tx.get(unitRef);
      if (unit.exists) tx.update(unitRef,{slots:domain.releaseSlots(unit.data().slots,ref.id),updatedAt:FieldValue.serverTimestamp()});
    }
    tx.update(ref,{status:'cancelled',updatedAt:FieldValue.serverTimestamp()});
  });
  return {ok:true};
}));
