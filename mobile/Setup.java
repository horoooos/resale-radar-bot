package ru.radar.avitoalerts;
import android.app.*;
import android.os.*;
import android.widget.*;
import android.content.*;
import android.provider.Settings;
import android.text.InputType;

public class Setup extends Activity {
  public void onCreate(Bundle state){
    super.onCreate(state);
    ScrollView scroll=new ScrollView(this);
    LinearLayout box=new LinearLayout(this);
    box.setOrientation(LinearLayout.VERTICAL);
    box.setPadding(42,80,42,50);
    scroll.addView(box);
    setContentView(scroll);
    TextView title=new TextView(this);
    title.setText("Радар · Avito");
    title.setTextSize(27);
    title.setTextColor(0xffbbf653);
    box.addView(title);
    TextView help=new TextView(this);
    help.setText("\n1. В Avito включите уведомления сохранённого поиска.\n\n2. В Mini App откройте «Поиски» → «Android» и вставьте ключ сюда.\n\n3. Разрешите доступ к уведомлениям. Android даёт широкий доступ. Радар обрабатывает только уведомления Avito, исключает переписки и передаёт боту лишь распознанную модель и цену либо сигнал о новой выдаче. Тексты и коды не отправляются.\n");
    help.setTextSize(16);
    box.addView(help);
    EditText key=new EditText(this);
    key.setHint("Ключ из Mini App");
    key.setInputType(InputType.TYPE_CLASS_TEXT|InputType.TYPE_TEXT_VARIATION_PASSWORD);
    box.addView(key);
    TextView status=new TextView(this);
    SharedPreferences prefs=getSharedPreferences("radar",0);
    status.setText(prefs.getString("status","Не подключено"));
    Button connect=new Button(this);
    connect.setText("Проверить ключ и подключить");
    box.addView(connect);
    connect.setOnClickListener(v->{
      String token=key.getText().toString().trim();
      if(!token.matches("[a-f0-9]{64}")){status.setText("Проверьте ключ");return;}
      connect.setEnabled(false);
      new Thread(()->{
        boolean ok=Alerts.send(token,"{\"test\":true}");
        runOnUiThread(()->{
          connect.setEnabled(true);
          if(!ok){status.setText("Нет соединения или ключ недействителен");return;}
          prefs.edit().putString("key",token).putString("status","Ключ проверен").apply();
          key.setText("");
          status.setText("Ключ проверен");
          startActivity(new Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS));
        });
      }).start();
    });
    Button off=new Button(this);
    off.setText("Отключить и удалить ключ");
    box.addView(off);
    off.setOnClickListener(v->{prefs.edit().clear().apply();status.setText("Отключено");startActivity(new Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS));});
    box.addView(status);
  }
}
