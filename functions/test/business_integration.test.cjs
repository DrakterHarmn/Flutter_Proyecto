const {test,before,after}=require('node:test');
const assert=require('node:assert/strict');
const {initializeApp,deleteApp}=require('firebase-admin/app');
const {getFirestore}=require('firebase-admin/firestore');
if (!process.env.FIRESTORE_EMULATOR_HOST || !process.env.FIREBASE_AUTH_EMULATOR_HOST || !process.env.GCLOUD_PROJECT?.startsWith('demo-')) throw Error('Estas pruebas solo pueden ejecutarse con emuladores y proyecto demo.');
const projectId=process.env.GCLOUD_PROJECT;
let app,db,clientA,clientB,operator;
const {unitKey}=require('../domain.cjs');
const fleet=require('../verified_fleet.json');
async function account(email){
 const response=await fetch('http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({email,password:'Demo-only-12345!',returnSecureToken:true})});
 const result=await response.json();assert.ok(result.idToken,JSON.stringify(result));return {uid:result.localId,token:result.idToken};
}
async function call(user,name,data){
 const response=await fetch(`http://127.0.0.1:5001/${projectId}/us-central1/${name}`,{method:'POST',headers:{'Content-Type':'application/json',Authorization:`Bearer ${user.token}`},body:JSON.stringify({data})});
 return {status:response.status,body:await response.json()};
}
function row(owner,id){
 const model=fleet.vehicles.find(v=>v.id==='fleet-rcp-picanto'),branch=fleet.branches[0];
 const start=new Date();start.setUTCDate(start.getUTCDate()+2);start.setUTCHours(0,0,0,0);
 const total=model.dailyRate*100*2;
 return {id,owner_id:owner,vehicle_id:model.id,company_id:branch.id,status:'request_pending',quote_context:JSON.stringify({branchId:branch.id,companyId:branch.companyId}),start_date:+start/1000,end_date:+start/1000+172800,days:2,total_cents:total,daily_rate_cents:model.dailyRate*100,insurance_cents:0,service_fee_cents:0,currency:model.currency,customer_name:'Cliente demo',country:'Perú',payment_method:'cash',approval_data:JSON.stringify({acceptedAt:new Date().toISOString(),totalCents:total,termsVersion:'request-review-v2'})};
}
before(async()=>{
 app=initializeApp({projectId});db=getFirestore(app);
 [clientA,clientB,operator]=await Promise.all([account('cliente-a@demo.invalid'),account('cliente-b@demo.invalid'),account('operador@demo.invalid')]);
 await db.collection('business_members').doc(operator.uid).set({companyId:'provider:rental-car-peru',companyName:'EMPRESA DE DEMOSTRACIÓN',active:true});
 await db.collection('business_settings').doc('provider:rental-car-peru').set({acceptingRequests:true});
 for(const client of [clientA,clientB]) await db.collection('account_data').doc(client.uid).set({payload:JSON.stringify({version:1,ownerId:client.uid,tables:{reservations:[row(client.uid,'reservation-demo')]}}),revision:1});
});
after(async()=>{await deleteApp(app);});
test('envío del cliente autenticado, aprobación del operador, rechazo por superposición y liberación de la unidad al cancelar',async()=>{
 assert.equal((await call(clientA,'saveRentalUnit',{companyId:'provider:rental-car-peru',vehicleId:'fleet-rcp-picanto',label:'DEMO-001',active:true})).status,403);
 assert.equal((await call(operator,'saveRentalUnit',{companyId:'provider:rental-car-peru',vehicleId:'fleet-rcp-picanto',label:'DEMO-001',active:true})).status,200);
 const requestA=`${clientA.uid}_reservation-demo`,requestB=`${clientB.uid}_reservation-demo`,unitId=unitKey('provider:rental-car-peru','DEMO-001');
 assert.equal((await call(clientA,'submitRentalRequest',{reservationId:'reservation-demo'})).status,200);
 assert.equal((await call(clientB,'submitRentalRequest',{reservationId:'reservation-demo'})).status,200);
 assert.equal((await call(clientA,'decideRentalRequest',{requestId:requestA,action:'confirm',unitId})).status,403);
 const decisions=await Promise.all([call(operator,'decideRentalRequest',{requestId:requestA,action:'confirm',unitId}),call(operator,'decideRentalRequest',{requestId:requestB,action:'confirm',unitId})]);
 assert.deepEqual(decisions.map(r=>r.status).sort(),[200,400]);
 const winner=decisions[0].status===200 ? clientA : clientB,loser=winner===clientA ? clientB : clientA;
 const winnerKey=`${winner.uid}_reservation-demo`,loserKey=`${loser.uid}_reservation-demo`;
 assert.equal((await db.collection('business_requests').doc(winnerKey).get()).data().paymentStatus,'unpaid');
 assert.equal((await call(loser,'cancelRentalRequest',{requestId:winnerKey})).status,403);
 assert.equal((await call(winner,'cancelRentalRequest',{requestId:winnerKey})).status,200);
 assert.equal((await call(operator,'decideRentalRequest',{requestId:loserKey,action:'confirm',unitId})).status,200);
 assert.equal((await call(loser,'submitRentalRequest',{reservationId:'reservation-demo'})).body.result.status,'confirmed');
});
