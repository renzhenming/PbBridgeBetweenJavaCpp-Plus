package com.rzm.nativesdkdemo;

import androidx.appcompat.app.AppCompatActivity;
import android.os.Bundle;
import android.widget.TextView;

import com.rzm.nativesdk.ObjectA;
import com.rzm.nativesdk.ObjectB;
import com.rzm.nativesdk.R;
import com.rzm.nativesdk.model.Result;
import com.rzm.nativesdk.proto.generated.UserInfo;

public class MainActivity extends AppCompatActivity {
    private TextView tvResult;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);
        tvResult = findViewById(R.id.tv_result);
        testObjectA();
        testObjectB();
    }

    private void testObjectA() {
        try (ObjectA objectA = new ObjectA()) {
            Result<Integer> calculateResult = objectA.calculate(10, 5, true);
            if (calculateResult.isSuccess()) {
                tvResult.append("ObjectA calculate(10+5)：" + calculateResult.getData() + "\n");
            } else {
                tvResult.append("ObjectA calculate失败：" + calculateResult.getMsg() + "\n");
            }
        } catch (Exception e) {
            tvResult.append("ObjectA测试异常：" + e.getMessage() + "\n");
        }
    }

    private void testObjectB() {
        try (ObjectB objectB = new ObjectB()) {
            Result<UserInfo> userInfoResult = objectB.getUserInfo("001");
            if (userInfoResult.isSuccess()) {
                UserInfo userInfo = userInfoResult.getData();
                tvResult.append("ObjectB getUserInfo：id=" + userInfo.getId() + ", name=" + userInfo.getName() + ", age=" + userInfo.getAge() + "\n");
            } else {
                tvResult.append("ObjectB getUserInfo失败：" + userInfoResult.getMsg() + "\n");
            }
        } catch (Exception e) {
            tvResult.append("ObjectB测试异常：" + e.getMessage() + "\n");
        }
    }
}