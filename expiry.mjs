import nodemailer from 'nodemailer';
const {SUPABASE_URL,SERVICE_KEY,SMTP_USER,SMTP_PASS,NOTIFY_TO}=process.env;
const r=await fetch(`${SUPABASE_URL}/rest/v1/customers?select=customer_id,legal_name,tl_expiry,eid_expiry&submitted_at=not.is.null`,{headers:{apikey:SERVICE_KEY,Authorization:`Bearer ${SERVICE_KEY}`}});
const days=d=>Math.ceil((new Date(d)-new Date())/864e5),L=[];
for(const c of await r.json())for(const[k,n]of[['tl_expiry','Trade licence'],['eid_expiry','Emirates ID']]){
 if(!c[k])continue;const d=days(c[k]);if(d<=60&&[60,30,14,7,0].includes(d)||d<0&&d%7==0)L.push(`${c.customer_id||'(no ID)'} · ${c.legal_name} · ${n} ${d<0?'EXPIRED '+(-d)+' days ago':'expires in '+d+' days'} (${c[k]})`)}
if(L.length)await nodemailer.createTransport({service:'gmail',auth:{user:SMTP_USER,pass:SMTP_PASS}}).sendMail({from:SMTP_USER,to:NOTIFY_TO,subject:`Document expiry alert (${L.length})`,text:L.join('\n')});
console.log(L.length?L.join('\n'):'Nothing due');
