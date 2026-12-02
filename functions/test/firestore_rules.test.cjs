const {test,before,after} = require('node:test');
const fs=require('node:fs');
const {initializeTestEnvironment,assertSucceeds,assertFails}=require('@firebase/rules-unit-testing');
const {doc,setDoc,getDoc,getDocs,collection,query,where,serverTimestamp}=require('firebase/firestore');
let env;
before(async()=>{
 env=await initializeTestEnvironment({projectId:'demo-rental-acceptance',firestore:{host:'127.0.0.1',port:8080,rules:fs.readFileSync('../firestore.rules','utf8')}});
 await env.clearFirestore();
});
after(async()=>{await env?.cleanup();});
test('dos usuarios con sesión tienen cuentas aisladas y no pueden falsificar revisiones',async()=>{
 const a=env.authenticatedContext('ana').firestore(),b=env.authenticatedContext('luis').firestore();
 await assertSucceeds(setDoc(doc(a,'account_data/ana'),{payload:'{"ownerId":"ana"}',revision:1,updatedAt:serverTimestamp()}));
 await assertSucceeds(getDoc(doc(a,'account_data/ana')));
 await assertFails(getDoc(doc(b,'account_data/ana')));
 await assertFails(setDoc(doc(b,'account_data/ana'),{payload:'{}',revision:2,updatedAt:serverTimestamp()}));
 await assertFails(setDoc(doc(a,'account_data/ana'),{payload:'{}',revision:99,updatedAt:serverTimestamp()}));
 await assertFails(getDocs(collection(a,'account_data')));
 await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(),'account_data/ana')));
});
test('los clientes no pueden asignarse roles, confirmar solicitudes ni registrar pagos falsos',async()=>{
 const a=env.authenticatedContext('ana').firestore();
 await assertFails(setDoc(doc(a,'business_members/ana'),{active:true,companyId:'company-a'}));
 await assertFails(setDoc(doc(a,'business_requests/ana_test'),{ownerId:'ana',companyId:'company-a',status:'confirmed',paymentStatus:'paid'}));
 await assertFails(setDoc(doc(a,'business_units/unit-a'),{active:true,companyId:'company-a'}));
});
test('el operador solo consulta su propia empresa y el cliente puede ver su propia solicitud',async()=>{
 await env.withSecurityRulesDisabled(async context=>{
  const db=context.firestore();
  await setDoc(doc(db,'business_members/operator'),{active:true,companyId:'company-a'});
  await setDoc(doc(db,'business_requests/ana_test'),{ownerId:'ana',companyId:'company-a',status:'pending'});
  await setDoc(doc(db,'business_requests/luis_test'),{ownerId:'luis',companyId:'company-b',status:'pending'});
 });
 const a=env.authenticatedContext('ana').firestore(), op=env.authenticatedContext('operator').firestore();
 await assertSucceeds(getDoc(doc(a,'business_requests/ana_test')));
 await assertSucceeds(getDoc(doc(a,'business_requests/ana_not-submitted')));
 await assertFails(getDoc(doc(a,'business_requests/luis_test')));
 await assertSucceeds(getDocs(query(collection(op,'business_requests'),where('companyId','==','company-a'))));
 await assertFails(getDocs(query(collection(op,'business_requests'),where('companyId','==','company-b'))));
 await assertFails(getDocs(collection(op,'business_requests')));
});
test('los clientes pueden leer la flota publicada de la empresa pero nunca modificarla',async()=>{
 const car={companyId:'provider:rental-car-peru',branchId:'branch:rental-car-la-victoria',name:'Hyundai Accent',brand:'Hyundai',category:'Sedán',kind:'car',dailyRate:95,currency:'PEN',seats:5,transmission:'Automática',fuel:'Gasolina',image:'assets/autos/hyundai.jpg',available:true};
 await env.withSecurityRulesDisabled(async context=>{await setDoc(doc(context.firestore(),'company_vehicles/v1'),car);});
 const ana=env.authenticatedContext('ana3').firestore();
 await assertSucceeds(getDoc(doc(ana,'company_vehicles/v1')));
 await assertSucceeds(getDocs(query(collection(ana,'company_vehicles'),where('available','==',true))));
 await assertFails(setDoc(doc(ana,'company_vehicles/v2'),car));
 await assertFails(setDoc(doc(ana,'company_vehicles/v1'),{...car,dailyRate:1}));
 await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(),'company_vehicles/v1')));
});
