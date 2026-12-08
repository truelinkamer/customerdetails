// Supabase Edge Function "notify": emails the customer about their account status.
import {createClient} from "https://esm.sh/@supabase/supabase-js@2.45.4";
import {SMTPClient} from "https://deno.land/x/denomailer@1.6.0/mod.ts";
const H={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Content-Type":"application/json"};
const COMPANY="True Link Government Transaction Center L.L.C";
Deno.serve(async(req)=>{
 if(req.method==="OPTIONS")return new Response("ok",{headers:H});
 const out=(o:unknown,s=200)=>new Response(JSON.stringify(o),{status:s,headers:H});
 try{
  const sb=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
  const tok=(req.headers.get("Authorization")||"").replace("Bearer ","");
  const{data:{user}}=await sb.auth.getUser(tok);
  if(!user)return out({error:"Not allowed"},401);          // only the signed-in admin
  const{id,link}=await req.json();
  const{data:c}=await sb.from("customers").select("*").eq("id",id).single();
  if(!c||!c.email)return out({error:"No email address on file"});
  const n=c.legal_name||"Customer";let subject="",body="";
  if(c.status==="accepted"){subject=`Your account is approved - Customer ID ${c.customer_id}`;
   body=`Dear ${n},\n\nYour registration with ${COMPANY} has been accepted.\n\nYour Customer ID: ${c.customer_id}\n\nPlease quote this ID in all communication.\n\nRegards,\n${COMPANY}`}
  else if(c.status==="rejected"){subject="Your registration was not accepted";
   body=`Dear ${n},\n\nWe could not accept your registration with ${COMPANY}.\n\nReason: ${c.admin_note}\n\nRegards,\n${COMPANY}`}
  else if(c.status==="info_needed"){subject="More information needed for your registration";
   body=`Dear ${n},\n\nTo complete your registration with ${COMPANY} we need:\n\n${c.admin_note}\n\nPlease open your link and update your details:\n${link}\n\nRegards,\n${COMPANY}`}
  else return out({error:"Nothing to send for this status"});
  const u=Deno.env.get("SMTP_USER")!;
  const m=new SMTPClient({connection:{hostname:Deno.env.get("SMTP_HOST")||"smtp.gmail.com",port:465,tls:true,auth:{username:u,password:Deno.env.get("SMTP_PASS")!}}});
  await m.send({from:u,to:c.email,subject,content:body});await m.close();
  return out({ok:true});
 }catch(e){return out({error:String(e.message||e)})}
});
