package ru.radar.avitoalerts;
import android.app.Notification;
import android.service.notification.*;
import android.content.SharedPreferences;
import java.util.concurrent.*;
import java.io.*;
import java.net.*;
import java.util.Date;
import org.json.JSONObject;

public class Alerts extends NotificationListenerService {
  private final ExecutorService queue=Executors.newSingleThreadExecutor();
  public void onNotificationPosted(StatusBarNotification sbn){
    if(!"com.avito.android".equals(sbn.getPackageName()))return;
    Notification n=sbn.getNotification();
    if(Notification.CATEGORY_MESSAGE.equals(n.category)||(n.flags&Notification.FLAG_GROUP_SUMMARY)!=0||n.extras.containsKey(Notification.EXTRA_MESSAGES))return;
    SharedPreferences prefs=getSharedPreferences("radar",0);
    String key=prefs.getString("key","");
    if(key.isEmpty())return;
    String text=n.extras.getCharSequence(Notification.EXTRA_TITLE,"")+"\n"+n.extras.getCharSequence(Notification.EXTRA_BIG_TEXT,n.extras.getCharSequence(Notification.EXTRA_TEXT,""));
    String[] facts=Filter.extract(text);
    if(facts==null)return;
    String body="{\"model\":"+JSONObject.quote(facts[0])+",\"price\":"+facts[1]+"}";
    queue.execute(()->{
      if(!key.equals(prefs.getString("key","")))return;
      boolean ok=send(key,body);
      prefs.edit().putString("status",(ok?"Доставлено · ":"Не удалось передать · ")+new Date()).apply();
    });
  }
  static boolean send(String key,String body){
    HttpURLConnection conn=null;
    try{
      conn=(HttpURLConnection)new URL("https://resale-radar-bot.v039ro73.workers.dev/api/mobile-event").openConnection();
      conn.setInstanceFollowRedirects(false);
      conn.setConnectTimeout(8000);
      conn.setReadTimeout(18000);
      conn.setRequestMethod("POST");
      conn.setRequestProperty("Authorization","Bearer "+key);
      conn.setRequestProperty("Content-Type","application/json");
      conn.setDoOutput(true);
      try(OutputStream out=conn.getOutputStream()){out.write(body.getBytes("UTF-8"));}
      return conn.getResponseCode()==200;
    }catch(Exception ignored){return false;}
    finally{if(conn!=null)conn.disconnect();}
  }
}
