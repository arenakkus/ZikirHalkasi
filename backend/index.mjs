import {initializeApp} from 'firebase-admin/app';
import {getAuth} from 'firebase-admin/auth';
import {getFirestore} from 'firebase-admin/firestore';
import {onRequest} from 'firebase-functions/v2/https';
import {defineBoolean} from 'firebase-functions/params';
import {scalableWeeklyHandler} from './scalable-weekly-handler.mjs';
initializeApp();
const db=getFirestore(),auth=getAuth();
const enabled=defineBoolean('ENABLE_WEEKLY_SERVICE',{default:false});
export const weeklyV2=onRequest({region:'europe-west1',maxInstances:3},async(req,res)=>{
 const eligible=async uid=>{
 const record=await db.collection('serviceEligibility').doc(uid).get();
 return record.exists&&record.data().approved===true&&record.data().revoked!==true;
 };
 return scalableWeeklyHandler({db,auth,eligible,enabled:enabled.value()})(req,res);
});
