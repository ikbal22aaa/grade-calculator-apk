package com.example.moyenne;

import android.graphics.Color;
import android.os.Bundle;
import android.text.InputType;
import android.util.TypedValue;
import android.view.View;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;

import androidx.appcompat.app.AppCompatActivity;

import java.util.ArrayList;
import java.util.List;

public class MainActivity extends AppCompatActivity {

    private LinearLayout modulesContainer;
    private Button btnCalculate;
    private TextView txtResult;

    private List<Module> moduleList;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        modulesContainer = findViewById(R.id.modulesContainer);
        btnCalculate = findViewById(R.id.btnCalculate);
        txtResult = findViewById(R.id.txtResult);

        initializeModules();
        buildUI();

        btnCalculate.setOnClickListener(new View.OnClickListener() {
            @Override
            public void onClick(View v) {
                calculateAverage();
            }
        });
    }

    @Override
    protected void onPause() {
        super.onPause();
        android.content.SharedPreferences sharedPreferences = getSharedPreferences("Grades", android.content.Context.MODE_PRIVATE);
        android.content.SharedPreferences.Editor editor = sharedPreferences.edit();

        for (Module module : moduleList) {
            if (module.examInput != null && module.examInput.getText() != null) {
                editor.putString(module.name + "_exam", module.examInput.getText().toString());
            }
            if (module.tdInput != null && module.tdInput.getText() != null) {
                editor.putString(module.name + "_td", module.tdInput.getText().toString());
            }
            if (module.tpInput != null && module.tpInput.getText() != null) {
                editor.putString(module.name + "_tp", module.tpInput.getText().toString());
            }
        }
        editor.apply();
    }

    private void initializeModules() {
        moduleList = new ArrayList<>();
        // Name, Coefficient, hasTD, hasTP
        moduleList.add(new Module("Anglais", 2.0, false, false));
        moduleList.add(new Module("Théorie de l'information et du codage", 2.0, true, false));
        moduleList.add(new Module("Compilation II", 3.0, true, true));
        moduleList.add(new Module("Algorithmique et complexité", 3.0, true, true));
        moduleList.add(new Module("Modélisation et simulation", 3.0, true, true));
        moduleList.add(new Module("Bases de données avancées II", 2.0, false, true));
        moduleList.add(new Module("Apprentissage automatique", 2.0, true, false));
        moduleList.add(new Module("Latex", 1.0, false, true));
    }

    private void buildUI() {
        android.content.SharedPreferences sharedPreferences = getSharedPreferences("Grades", android.content.Context.MODE_PRIVATE);

        for (Module module : moduleList) {
            LinearLayout card = new LinearLayout(this);
            card.setOrientation(LinearLayout.VERTICAL);
            LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
            params.setMargins(0, 0, 0, 24);
            card.setLayoutParams(params);
            card.setBackgroundColor(Color.WHITE);
            card.setPadding(32, 32, 32, 32);
            card.setElevation(4f);

            // Title
            TextView title = new TextView(this);
            title.setText(module.name + " (Coef: " + module.coef + ")");
            title.setTextSize(TypedValue.COMPLEX_UNIT_SP, 16);
            title.setTextColor(Color.BLACK);
            title.setTypeface(null, android.graphics.Typeface.BOLD);
            card.addView(title);

            // Inputs Layout
            LinearLayout inputsLayout = new LinearLayout(this);
            inputsLayout.setOrientation(LinearLayout.HORIZONTAL);
            inputsLayout.setWeightSum(3);
            LinearLayout.LayoutParams inputsParams = new LinearLayout.LayoutParams(
                    LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
            inputsParams.setMargins(0, 16, 0, 0);
            inputsLayout.setLayoutParams(inputsParams);

            // Exam Input
            module.examInput = createInput("Examen");
            module.examInput.setText(sharedPreferences.getString(module.name + "_exam", ""));
            inputsLayout.addView(module.examInput);

            // TD Input
            if (module.hasTD) {
                module.tdInput = createInput("TD");
                module.tdInput.setText(sharedPreferences.getString(module.name + "_td", ""));
                inputsLayout.addView(module.tdInput);
            }

            // TP Input
            if (module.hasTP) {
                module.tpInput = createInput("TP");
                module.tpInput.setText(sharedPreferences.getString(module.name + "_tp", ""));
                inputsLayout.addView(module.tpInput);
            }

            card.addView(inputsLayout);
            modulesContainer.addView(card);
        }
    }

    private EditText createInput(String hint) {
        EditText editText = new EditText(this);
        LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(
                0, LinearLayout.LayoutParams.WRAP_CONTENT, 1.0f);
        params.setMargins(8, 0, 8, 0);
        editText.setLayoutParams(params);
        editText.setHint(hint);
        editText.setInputType(InputType.TYPE_CLASS_NUMBER | InputType.TYPE_NUMBER_FLAG_DECIMAL);
        editText.setTextSize(TypedValue.COMPLEX_UNIT_SP, 14);
        return editText;
    }

    private void calculateAverage() {
        double totalSum = 0;
        double totalCoef = 0;

        for (Module module : moduleList) {
            double exam = getDoubleValue(module.examInput);
            double moduleAvg = exam; // default if no TD/TP
            
            if (module.hasTD && module.hasTP) {
                double td = getDoubleValue(module.tdInput);
                double tp = getDoubleValue(module.tpInput);
                moduleAvg = 0.6 * exam + 0.4 * ((td + tp) / 2.0);
            } else if (module.hasTD) {
                double td = getDoubleValue(module.tdInput);
                moduleAvg = 0.6 * exam + 0.4 * td;
            } else if (module.hasTP) {
                double tp = getDoubleValue(module.tpInput);
                moduleAvg = 0.6 * exam + 0.4 * tp;
            }

            totalSum += moduleAvg * module.coef;
            totalCoef += module.coef;
        }

        if (totalCoef > 0) {
            double finalAverage = totalSum / totalCoef;
            txtResult.setText(String.format("Moyenne Générale: %.2f", finalAverage));
        } else {
            Toast.makeText(this, "Erreur dans le calcul des coefficients", Toast.LENGTH_SHORT).show();
        }
    }

    private double getDoubleValue(EditText editText) {
        if (editText == null || editText.getText() == null) return 0.0;
        String val = editText.getText().toString().trim();
        if (val.isEmpty()) return 0.0;
        try {
            return Double.parseDouble(val);
        } catch (NumberFormatException e) {
            return 0.0;
        }
    }

    class Module {
        String name;
        double coef;
        boolean hasTD;
        boolean hasTP;

        EditText examInput;
        EditText tdInput;
        EditText tpInput;

        Module(String name, double coef, boolean hasTD, boolean hasTP) {
            this.name = name;
            this.coef = coef;
            this.hasTD = hasTD;
            this.hasTP = hasTP;
        }
    }
}
