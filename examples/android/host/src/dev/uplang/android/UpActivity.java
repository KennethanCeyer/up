package dev.uplang.android;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.RectF;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Bundle;
import android.text.Editable;
import android.text.TextWatcher;
import android.util.Log;
import android.util.TypedValue;
import android.view.Choreographer;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.view.inputmethod.EditorInfo;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.HorizontalScrollView;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.RadioButton;
import android.widget.RadioGroup;
import android.widget.ScrollView;
import android.widget.SeekBar;
import android.widget.Switch;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.Arrays;
import java.util.HashMap;
import java.util.Map;

public class UpActivity extends Activity {
    private static final String TAG = "UpApp";

    private FrameLayout rootHost;
    private boolean darkTheme = false;
    private AlertDialog activeDialog = null;
    private final Map<String, String> liveInputs = new HashMap<>();
    private String lastFocusedInputId = null;

    // Monochrome adaptive palette (flat, zero drop shadows, crisp 1dp borders)
    private int bgPrimary() { return darkTheme ? 0xFF000000 : 0xFFFFFFFF; }
    private int bgSurface() { return darkTheme ? 0xFF0A0A0A : 0xFFF7F7F7; }
    private int bgElevated() { return darkTheme ? 0xFF141414 : 0xFFEEEEEE; }
    private int borderSubtle() { return darkTheme ? 0xFF262626 : 0xFFE2E2E2; }
    private int borderStrong() { return darkTheme ? 0xFF404040 : 0xFFCCCCCC; }
    private int textPrimary() { return darkTheme ? 0xFFFFFFFF : 0xFF000000; }
    private int textSecondary() { return darkTheme ? 0xFFA3A3A3 : 0xFF525252; }
    private int textMuted() { return darkTheme ? 0xFF737373 : 0xFF737373; }
    private int accentBg() { return darkTheme ? 0xFFFFFFFF : 0xFF000000; }
    private int accentFg() { return darkTheme ? 0xFF000000 : 0xFFFFFFFF; }

    private int dp(int v) {
        return Math.round(TypedValue.applyDimension(
            TypedValue.COMPLEX_UNIT_DIP, v, getResources().getDisplayMetrics()));
    }

    private GradientDrawable boxDrawable(int fill, int stroke, int radiusDp) {
        GradientDrawable d = new GradientDrawable();
        d.setColor(fill);
        if (stroke != 0) d.setStroke(dp(1), stroke);
        if (radiusDp > 0) d.setCornerRadius(dp(radiusDp));
        return d;
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        rootHost = new FrameLayout(this);
        rootHost.setLayoutParams(new FrameLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        setContentView(rootHost);

        long t0 = System.nanoTime();
        String treeJson = UpBridge.nativeInit();
        long mem = UpBridge.nativeMemLive();
        renderTree(treeJson);
        long ms = (System.nanoTime() - t0) / 1000000L;
        Log.i(TAG, "init complete | memLive=" + mem + " | renderMs=" + ms);
        maybeRunBench();
    }

    private void maybeRunBench() {
        String mode = getIntent() != null ? getIntent().getStringExtra("bench") : null;
        if (mode == null || mode.isEmpty()) return;
        if ("ui".equals(mode)) {
            final int totalFrames = 100;
            final double[] frameMs = new double[totalFrames];
            final int[] idx = {0};
            final long[] maxMem = {0};
            Choreographer.getInstance().postFrameCallback(new Choreographer.FrameCallback() {
                @Override
                public void doFrame(long frameTimeNanos) {
                    int k = idx[0];
                    long t0 = System.nanoTime();
                    String treeJson = UpBridge.nativeDispatch("bench_ui_step", "");
                    renderTree(treeJson);
                    long t1 = System.nanoTime();
                    frameMs[k] = (t1 - t0) / 1000000.0;
                    long m = UpBridge.nativeMemLive();
                    if (m > maxMem[0]) maxMem[0] = m;
                    idx[0] = k + 1;
                    if (idx[0] < totalFrames) {
                        Choreographer.getInstance().postFrameCallback(this);
                    } else {
                        String chk = UpBridge.nativeDispatch("bench_ui_checksum", "");
                        Arrays.sort(frameMs);
                        double sum = 0.0;
                        for (double v : frameMs) sum += v;
                        double avg = sum / totalFrames;
                        double med = (frameMs[49] + frameMs[50]) / 2.0;
                        double p95 = frameMs[94];
                        Log.i(TAG, String.format(java.util.Locale.US,
                            "BENCH_UI|frames=%d|build_median_ms=%.3f|build_p95_ms=%.3f|build_avg_ms=%.3f|checksum=%s|memLive=%d",
                            totalFrames, med, p95, avg, chk, maxMem[0]));
                    }
                }
            });
        } else if ("compute".equals(mode)) {
            rootHost.post(new Runnable() {
                @Override
                public void run() {
                    // 1 warmup + 5 measured runs -> report median per kernel
                    String last = UpBridge.nativeDispatch("bench_compute", "");
                    int runs = 5;
                    double[] nb = new double[runs];
                    double[] bt = new double[runs];
                    double[] js = new double[runs];
                    double[] tot = new double[runs];
                    for (int r = 0; r < runs; r++) {
                        last = UpBridge.nativeDispatch("bench_compute", "");
                        for (String part : last.split("\\|")) {
                            if (part.startsWith("nbody_ms=")) nb[r] = Double.parseDouble(part.substring(9));
                            else if (part.startsWith("trees_ms=")) bt[r] = Double.parseDouble(part.substring(9));
                            else if (part.startsWith("json_ms=")) js[r] = Double.parseDouble(part.substring(8));
                            else if (part.startsWith("total_ms=")) tot[r] = Double.parseDouble(part.substring(9));
                        }
                    }
                    Arrays.sort(nb); Arrays.sort(bt); Arrays.sort(js); Arrays.sort(tot);
                    long mem = UpBridge.nativeMemLive();
                    Log.i(TAG, String.format(java.util.Locale.US,
                        "BENCH_COMPUTE_MEDIAN|nbody_ms=%.2f|trees_ms=%.2f|json_ms=%.2f|total_ms=%.2f|memLive=%d|raw=%s",
                        nb[2], bt[2], js[2], tot[2], mem, last));
                }
            });
        }
    }

    private void dispatch(String action, String payload) {
        if (action == null || action.isEmpty()) return;
        long t0 = System.nanoTime();
        String treeJson = UpBridge.nativeDispatch(action, payload == null ? "" : payload);
        long mem = UpBridge.nativeMemLive();
        renderTree(treeJson);
        long ms = (System.nanoTime() - t0) / 1000000L;
        Log.i(TAG, "dispatch action=" + action + " | memLive=" + mem + " | renderMs=" + ms);
    }

    private void renderTree(String jsonStr) {
        try {
            JSONObject root = new JSONObject(jsonStr);
            JSONObject props = root.optJSONObject("props");
            if (props == null) props = new JSONObject();
            darkTheme = "true".equals(props.optString("dark", "false"));

            Window win = getWindow();
            if (win != null) {
                win.setStatusBarColor(bgPrimary());
                win.setNavigationBarColor(bgPrimary());
                View decor = win.getDecorView();
                int flags = decor.getSystemUiVisibility();
                if (darkTheme) {
                    flags &= ~View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR;
                } else {
                    flags |= View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR;
                }
                decor.setSystemUiVisibility(flags);
            }

            rootHost.removeAllViews();
            rootHost.setBackgroundColor(bgPrimary());
            View built = buildScaffold(root, props);
            rootHost.addView(built, new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));

            // Dialog support
            String dlgTitle = props.optString("dialogTitle", "");
            if (activeDialog != null && activeDialog.isShowing()) {
                activeDialog.dismiss();
                activeDialog = null;
            }
            if (!dlgTitle.isEmpty()) {
                String dlgMsg = props.optString("dialogMessage", "");
                String confirmLbl = props.optString("dialogConfirmLabel", "OK");
                final String confirmAct = props.optString("dialogConfirmAction", "");
                final String cancelAct = props.optString("dialogCancelAction", "");
                AlertDialog.Builder b = new AlertDialog.Builder(this);
                b.setTitle(dlgTitle);
                b.setMessage(dlgMsg);
                b.setPositiveButton(confirmLbl, (d, w) -> dispatch(confirmAct, ""));
                if (!cancelAct.isEmpty()) {
                    b.setNegativeButton("Cancel", (d, w) -> dispatch(cancelAct, ""));
                }
                b.setOnCancelListener(d -> { if (!cancelAct.isEmpty()) dispatch(cancelAct, ""); });
                activeDialog = b.show();
            }
        } catch (Exception e) {
            Log.e(TAG, "renderTree error: " + e.getMessage(), e);
            TextView err = new TextView(this);
            err.setText("Render error: " + e.getMessage());
            err.setTextColor(Color.RED);
            err.setPadding(dp(16), dp(48), dp(16), dp(16));
            rootHost.removeAllViews();
            rootHost.addView(err);
        }
    }

    private View buildScaffold(JSONObject node, JSONObject props) {
        FrameLayout frame = new FrameLayout(this);
        frame.setBackgroundColor(bgPrimary());

        LinearLayout shell = new LinearLayout(this);
        shell.setOrientation(LinearLayout.VERTICAL);
        shell.setLayoutParams(new FrameLayout.LayoutParams(
            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));

        // Top AppBar
        LinearLayout appBar = new LinearLayout(this);
        appBar.setOrientation(LinearLayout.HORIZONTAL);
        appBar.setGravity(Gravity.CENTER_VERTICAL);
        appBar.setBackgroundColor(bgPrimary());
        appBar.setPadding(dp(16), dp(40), dp(16), dp(12));

        String drawerToggle = props.optString("drawerToggleAction", "");
        if (!drawerToggle.isEmpty()) {
            TextView menuBtn = new TextView(this);
            menuBtn.setText("Menu");
            menuBtn.setContentDescription("drawer_toggle");
            menuBtn.setTextSize(TypedValue.COMPLEX_UNIT_SP, 13);
            menuBtn.setTextColor(textPrimary());
            menuBtn.setTypeface(Typeface.DEFAULT_BOLD);
            menuBtn.setPadding(dp(10), dp(6), dp(10), dp(6));
            menuBtn.setBackground(boxDrawable(bgSurface(), borderSubtle(), 6));
            menuBtn.setOnClickListener(v -> dispatch(drawerToggle, ""));
            LinearLayout.LayoutParams mlp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
            mlp.rightMargin = dp(12);
            appBar.addView(menuBtn, mlp);
        }

        LinearLayout titleCol = new LinearLayout(this);
        titleCol.setOrientation(LinearLayout.VERTICAL);
        TextView titleView = new TextView(this);
        titleView.setText(node.optString("text", "up App"));
        titleView.setContentDescription("appbar_title");
        titleView.setTextSize(TypedValue.COMPLEX_UNIT_SP, 19);
        titleView.setTypeface(Typeface.DEFAULT_BOLD);
        titleView.setTextColor(textPrimary());
        titleCol.addView(titleView);

        String subtitle = props.optString("subtitle", "");
        if (!subtitle.isEmpty()) {
            TextView subView = new TextView(this);
            subView.setText(subtitle);
            subView.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12);
            subView.setTextColor(textSecondary());
            titleCol.addView(subView);
        }
        appBar.addView(titleCol, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));

        String abLabel = props.optString("appBarActionLabel", "");
        final String abAction = props.optString("appBarActionId", "");
        if (!abLabel.isEmpty()) {
            TextView abBtn = new TextView(this);
            abBtn.setText(abLabel);
            abBtn.setContentDescription("appbar_action");
            abBtn.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12);
            abBtn.setTypeface(Typeface.DEFAULT_BOLD);
            abBtn.setTextColor(textPrimary());
            abBtn.setPadding(dp(12), dp(6), dp(12), dp(6));
            abBtn.setBackground(boxDrawable(bgSurface(), borderSubtle(), 6));
            abBtn.setOnClickListener(v -> dispatch(abAction, ""));
            appBar.addView(abBtn);
        }
        shell.addView(appBar);

        View topDiv = new View(this);
        topDiv.setBackgroundColor(borderSubtle());
        shell.addView(topDiv, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(1)));

        // Main body container
        LinearLayout bodyWrap = new LinearLayout(this);
        bodyWrap.setOrientation(LinearLayout.VERTICAL);
        JSONArray kids = node.optJSONArray("children");
        if (kids != null) {
            for (int i = 0; i < kids.length(); i++) {
                JSONObject child = kids.optJSONObject(i);
                if (child == null) continue;
                View cv = buildNode(child, true);
                LinearLayout.LayoutParams lp = makeChildParams(child, true, 0);
                if (kids.length() == 1 && lp.weight == 0f && ("scroll".equals(child.optString("kind")) || "center".equals(child.optString("kind")))) {
                    lp.height = 0;
                    lp.weight = 1f;
                }
                bodyWrap.addView(cv, lp);
            }
        }
        shell.addView(bodyWrap, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, 1f));

        // Optional Snackbar
        String snack = props.optString("snackbar", "");
        if (!snack.isEmpty()) {
            LinearLayout sb = new LinearLayout(this);
            sb.setOrientation(LinearLayout.HORIZONTAL);
            sb.setGravity(Gravity.CENTER_VERTICAL);
            sb.setBackgroundColor(accentBg());
            sb.setPadding(dp(16), dp(12), dp(16), dp(12));
            TextView st = new TextView(this);
            st.setText(snack);
            st.setContentDescription("snackbar_text");
            st.setTextColor(accentFg());
            st.setTextSize(TypedValue.COMPLEX_UNIT_SP, 13);
            sb.addView(st, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));

            String sActLbl = props.optString("snackbarAction", "");
            final String sActId = props.optString("snackbarActionId", "");
            if (!sActLbl.isEmpty()) {
                TextView sBtn = new TextView(this);
                sBtn.setText(sActLbl);
                sBtn.setTextColor(accentFg());
                sBtn.setTypeface(Typeface.DEFAULT_BOLD);
                sBtn.setTextSize(TypedValue.COMPLEX_UNIT_SP, 13);
                sBtn.setPadding(dp(10), dp(4), dp(4), dp(4));
                sBtn.setOnClickListener(v -> dispatch(sActId, ""));
                sb.addView(sBtn);
            }
            shell.addView(sb);
        }

        // Optional Bottom Navigation Bar
        String bnItems = props.optString("bottomNavItems", "");
        if (!bnItems.isEmpty()) {
            View bDiv = new View(this);
            bDiv.setBackgroundColor(borderSubtle());
            shell.addView(bDiv, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(1)));

            LinearLayout navBar = new LinearLayout(this);
            navBar.setOrientation(LinearLayout.HORIZONTAL);
            navBar.setBackgroundColor(bgPrimary());
            navBar.setPadding(dp(8), dp(8), dp(8), dp(16));
            String active = props.optString("bottomNavActive", "");
            final String navAct = props.optString("bottomNavAction", "");
            for (String raw : bnItems.split("\\|")) {
                if (raw.isEmpty()) continue;
                String[] kv = raw.split(":", 2);
                final String itemId = kv[0];
                String label = kv.length > 1 ? kv[1] : kv[0];
                boolean isSel = itemId.equals(active);
                TextView tv = new TextView(this);
                tv.setText(label);
                tv.setContentDescription("nav_" + itemId);
                tv.setGravity(Gravity.CENTER);
                tv.setTextSize(TypedValue.COMPLEX_UNIT_SP, 13);
                tv.setTypeface(isSel ? Typeface.DEFAULT_BOLD : Typeface.DEFAULT);
                tv.setTextColor(isSel ? accentFg() : textSecondary());
                tv.setPadding(dp(8), dp(10), dp(8), dp(10));
                if (isSel) tv.setBackground(boxDrawable(accentBg(), 0, 8));
                tv.setOnClickListener(v -> dispatch(navAct, itemId));
                navBar.addView(tv, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
            }
            shell.addView(navBar);
        }

        frame.addView(shell);

        // Optional FloatingActionButton
        String fabLabel = props.optString("fabLabel", "");
        final String fabAction = props.optString("fabAction", "");
        if (!fabLabel.isEmpty()) {
            TextView fab = new TextView(this);
            fab.setText(fabLabel);
            fab.setContentDescription("fab_button");
            fab.setGravity(Gravity.CENTER);
            fab.setTextSize(TypedValue.COMPLEX_UNIT_SP, 22);
            fab.setTypeface(Typeface.DEFAULT_BOLD);
            fab.setTextColor(accentFg());
            fab.setBackground(boxDrawable(accentBg(), borderStrong(), 28));
            fab.setOnClickListener(v -> dispatch(fabAction, ""));
            FrameLayout.LayoutParams flp = new FrameLayout.LayoutParams(dp(56), dp(56));
            flp.gravity = Gravity.BOTTOM | Gravity.END;
            flp.rightMargin = dp(20);
            int baseBottom = bnItems.isEmpty() ? dp(24) : dp(84);
            if (!snack.isEmpty()) baseBottom += dp(56);
            flp.bottomMargin = baseBottom;
            frame.addView(fab, flp);
        }

        // Optional Navigation Drawer Overlay
        if ("true".equals(props.optString("drawerOpen", "false"))) {
            LinearLayout overlay = new LinearLayout(this);
            overlay.setOrientation(LinearLayout.HORIZONTAL);
            overlay.setBackgroundColor(0x88000000);
            overlay.setOnClickListener(v -> dispatch(drawerToggle, ""));

            LinearLayout panel = new LinearLayout(this);
            panel.setOrientation(LinearLayout.VERTICAL);
            panel.setBackgroundColor(bgPrimary());
            panel.setPadding(dp(20), dp(48), dp(20), dp(20));
            panel.setClickable(true);

            TextView hdr = new TextView(this);
            hdr.setText("Navigation");
            hdr.setTextSize(TypedValue.COMPLEX_UNIT_SP, 18);
            hdr.setTypeface(Typeface.DEFAULT_BOLD);
            hdr.setTextColor(textPrimary());
            hdr.setPadding(0, 0, 0, dp(16));
            panel.addView(hdr);

            String dItems = props.optString("drawerItems", "");
            String dActive = props.optString("drawerActive", "");
            final String dAct = props.optString("drawerAction", "");
            for (String raw : dItems.split("\\|")) {
                if (raw.isEmpty()) continue;
                String[] kv = raw.split(":", 2);
                final String dId = kv[0];
                String dLbl = kv.length > 1 ? kv[1] : kv[0];
                boolean sel = dId.equals(dActive);
                TextView row = new TextView(this);
                row.setText(dLbl);
                row.setContentDescription("drawer_" + dId);
                row.setTextSize(TypedValue.COMPLEX_UNIT_SP, 15);
                row.setTypeface(sel ? Typeface.DEFAULT_BOLD : Typeface.DEFAULT);
                row.setTextColor(sel ? accentFg() : textPrimary());
                row.setPadding(dp(12), dp(12), dp(12), dp(12));
                row.setBackground(boxDrawable(sel ? accentBg() : bgSurface(), borderSubtle(), 8));
                row.setOnClickListener(v -> dispatch(dAct, dId));
                LinearLayout.LayoutParams rlp = new LinearLayout.LayoutParams(
                    ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
                rlp.bottomMargin = dp(8);
                panel.addView(row, rlp);
            }

            overlay.addView(panel, new LinearLayout.LayoutParams(dp(260), ViewGroup.LayoutParams.MATCH_PARENT));
            frame.addView(overlay, new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.MATCH_PARENT));
        }

        return frame;
    }

    private LinearLayout.LayoutParams makeChildParams(JSONObject child, boolean parentVertical, int gapDp) {
        JSONObject p = child.optJSONObject("props");
        if (p == null) p = new JSONObject();
        int flex = optInt(p, "flex", 0);
        String kind = child.optString("kind", "");
        LinearLayout.LayoutParams lp;
        if ("divider".equals(kind)) {
            boolean vert = "true".equals(p.optString("vertical", "false"));
            lp = vert
                ? new LinearLayout.LayoutParams(dp(1), ViewGroup.LayoutParams.MATCH_PARENT)
                : new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(1));
        } else if ("spacer".equals(kind)) {
            int sz = optInt(p, "size", 8);
            if (flex > 0) {
                lp = parentVertical
                    ? new LinearLayout.LayoutParams(dp(1), 0, (float) flex)
                    : new LinearLayout.LayoutParams(0, dp(1), (float) flex);
            } else {
                lp = parentVertical
                    ? new LinearLayout.LayoutParams(dp(1), dp(sz))
                    : new LinearLayout.LayoutParams(dp(sz), dp(1));
            }
        } else if (flex > 0) {
            lp = parentVertical
                ? new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, 0, (float) flex)
                : new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, (float) flex);
        } else if (parentVertical) {
            boolean wrapW = "button".equals(kind) || "badge".equals(kind) || "chip".equals(kind);
            lp = new LinearLayout.LayoutParams(
                wrapW ? ViewGroup.LayoutParams.WRAP_CONTENT : ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.WRAP_CONTENT);
        } else {
            lp = new LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
        }
        if (gapDp > 0) {
            if (parentVertical) lp.topMargin = dp(gapDp);
            else lp.leftMargin = dp(gapDp);
        }
        return lp;
    }

    private int optInt(JSONObject p, String k, int def) {
        if (p == null || !p.has(k)) return def;
        try { return Integer.parseInt(p.optString(k, String.valueOf(def))); }
        catch (Exception e) { return def; }
    }

    private int resolveColor(String name) {
        if ("muted".equals(name) || "secondary".equals(name)) return textSecondary();
        if ("tertiary".equals(name)) return textMuted();
        if ("accent".equals(name)) return accentBg();
        if (name != null && name.startsWith("#")) {
            try { return Color.parseColor(name); } catch (Exception ignored) {}
        }
        return textPrimary();
    }

    private View buildNode(JSONObject node, boolean parentVertical) {
        String kind = node.optString("kind", "column");
        String id = node.optString("id", "");
        String text = node.optString("text", "");
        JSONObject props = node.optJSONObject("props");
        if (props == null) props = new JSONObject();
        JSONArray kids = node.optJSONArray("children");

        switch (kind) {
            case "column":
            case "row": {
                boolean vert = "column".equals(kind);
                LinearLayout ll = new LinearLayout(this);
                ll.setOrientation(vert ? LinearLayout.VERTICAL : LinearLayout.HORIZONTAL);
                if (!id.isEmpty()) ll.setContentDescription(id);
                int pad = optInt(props, "padding", 0);
                if (pad > 0) ll.setPadding(dp(pad), dp(pad), dp(pad), dp(pad));
                String align = props.optString("align", vert ? "stretch" : "center");
                if ("center".equals(align)) ll.setGravity(Gravity.CENTER);
                else if ("end".equals(align)) ll.setGravity(Gravity.END | Gravity.CENTER_VERTICAL);
                else if (!vert) ll.setGravity(Gravity.CENTER_VERTICAL);

                String bg = props.optString("bg", "");
                boolean border = "true".equals(props.optString("border", "false"));
                int radius = optInt(props, "radius", 0);
                if (!bg.isEmpty() || border) {
                    int fill = "surface".equals(bg) ? bgSurface() : ("elevated".equals(bg) ? bgElevated() : ("accent".equals(bg) ? accentBg() : 0));
                    ll.setBackground(boxDrawable(fill, border ? borderSubtle() : 0, radius));
                }

                int gap = optInt(props, "gap", 8);
                if (kids != null) {
                    for (int i = 0; i < kids.length(); i++) {
                        JSONObject ch = kids.optJSONObject(i);
                        if (ch == null) continue;
                        View cv = buildNode(ch, vert);
                        LinearLayout.LayoutParams lp = makeChildParams(ch, vert, i > 0 ? gap : 0);
                        if (vert && "center".equals(align) && lp.width == ViewGroup.LayoutParams.MATCH_PARENT) {
                            lp.width = ViewGroup.LayoutParams.WRAP_CONTENT;
                        }
                        ll.addView(cv, lp);
                    }
                }
                return ll;
            }

            case "center": {
                LinearLayout ll = new LinearLayout(this);
                ll.setOrientation(LinearLayout.VERTICAL);
                ll.setGravity(Gravity.CENTER);
                int pad = optInt(props, "padding", 16);
                ll.setPadding(dp(pad), dp(pad), dp(pad), dp(pad));
                if (kids != null) {
                    for (int i = 0; i < kids.length(); i++) {
                        JSONObject ch = kids.optJSONObject(i);
                        if (ch == null) continue;
                        View cv = buildNode(ch, true);
                        ll.addView(cv, new LinearLayout.LayoutParams(
                            ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT));
                    }
                }
                return ll;
            }

            case "expanded": {
                LinearLayout ll = new LinearLayout(this);
                ll.setOrientation(LinearLayout.VERTICAL);
                if (kids != null) {
                    for (int i = 0; i < kids.length(); i++) {
                        JSONObject ch = kids.optJSONObject(i);
                        if (ch == null) continue;
                        ll.addView(buildNode(ch, true), new LinearLayout.LayoutParams(
                            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
                    }
                }
                return ll;
            }

            case "stack": {
                FrameLayout fl = new FrameLayout(this);
                if (!id.isEmpty()) fl.setContentDescription(id);
                int pad = optInt(props, "padding", 0);
                if (pad > 0) fl.setPadding(dp(pad), dp(pad), dp(pad), dp(pad));
                int h = optInt(props, "height", 0);
                if (h > 0) fl.setMinimumHeight(dp(h));
                String bg = props.optString("bg", "");
                boolean border = "true".equals(props.optString("border", "false"));
                int radius = optInt(props, "radius", 8);
                if (!bg.isEmpty() || border) {
                    int fill = "surface".equals(bg) ? bgSurface() : ("elevated".equals(bg) ? bgElevated() : bgSurface());
                    fl.setBackground(boxDrawable(fill, border ? borderSubtle() : 0, radius));
                }
                if (kids != null) {
                    for (int i = 0; i < kids.length(); i++) {
                        JSONObject ch = kids.optJSONObject(i);
                        if (ch == null) continue;
                        if ("positioned".equals(ch.optString("kind"))) {
                            JSONObject pp = ch.optJSONObject("props");
                            String pa = pp != null ? pp.optString("align", "topLeft") : "topLeft";
                            int margin = optInt(pp, "margin", 0);
                            JSONArray pk = ch.optJSONArray("children");
                            if (pk != null && pk.length() > 0) {
                                View inner = buildNode(pk.optJSONObject(0), true);
                                FrameLayout.LayoutParams flp = new FrameLayout.LayoutParams(
                                    ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
                                if ("topRight".equals(pa)) flp.gravity = Gravity.TOP | Gravity.END;
                                else if ("bottomRight".equals(pa)) flp.gravity = Gravity.BOTTOM | Gravity.END;
                                else if ("bottomLeft".equals(pa)) flp.gravity = Gravity.BOTTOM | Gravity.START;
                                else if ("center".equals(pa)) flp.gravity = Gravity.CENTER;
                                else flp.gravity = Gravity.TOP | Gravity.START;
                                if (margin > 0) flp.setMargins(dp(margin), dp(margin), dp(margin), dp(margin));
                                fl.addView(inner, flp);
                            }
                        } else {
                            fl.addView(buildNode(ch, true), new FrameLayout.LayoutParams(
                                ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
                        }
                    }
                }
                return fl;
            }

            case "scroll": {
                boolean horiz = "true".equals(props.optString("horizontal", "false"));
                int pad = optInt(props, "padding", 0);
                LinearLayout inner = new LinearLayout(this);
                inner.setOrientation(horiz ? LinearLayout.HORIZONTAL : LinearLayout.VERTICAL);
                if (pad > 0) inner.setPadding(dp(pad), dp(pad), dp(pad), dp(pad));
                if (kids != null) {
                    for (int i = 0; i < kids.length(); i++) {
                        JSONObject ch = kids.optJSONObject(i);
                        if (ch == null) continue;
                        inner.addView(buildNode(ch, !horiz), makeChildParams(ch, !horiz, i > 0 ? 8 : 0));
                    }
                }
                if (horiz) {
                    HorizontalScrollView hsv = new HorizontalScrollView(this);
                    hsv.setHorizontalScrollBarEnabled(false);
                    hsv.addView(inner);
                    return hsv;
                } else {
                    ScrollView sv = new ScrollView(this);
                    sv.setFillViewport(true);
                    sv.addView(inner);
                    return sv;
                }
            }

            case "grid": {
                int cols = Math.max(1, optInt(props, "columns", 2));
                int gap = optInt(props, "gap", 10);
                int pad = optInt(props, "padding", 0);
                LinearLayout grid = new LinearLayout(this);
                grid.setOrientation(LinearLayout.VERTICAL);
                if (pad > 0) grid.setPadding(dp(pad), dp(pad), dp(pad), dp(pad));
                if (kids != null) {
                    int n = kids.length();
                    for (int i = 0; i < n; i += cols) {
                        LinearLayout row = new LinearLayout(this);
                        row.setOrientation(LinearLayout.HORIZONTAL);
                        for (int c = 0; c < cols; c++) {
                            int idx = i + c;
                            LinearLayout.LayoutParams clp = new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f);
                            if (c > 0) clp.leftMargin = dp(gap);
                            if (idx < n) {
                                row.addView(buildNode(kids.optJSONObject(idx), true), clp);
                            } else {
                                row.addView(new View(this), clp);
                            }
                        }
                        LinearLayout.LayoutParams rlp = new LinearLayout.LayoutParams(
                            ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT);
                        if (i > 0) rlp.topMargin = dp(gap);
                        grid.addView(row, rlp);
                    }
                }
                return grid;
            }

            case "wrap": {
                int gap = optInt(props, "gap", 8);
                HorizontalScrollView hsv = new HorizontalScrollView(this);
                hsv.setHorizontalScrollBarEnabled(false);
                LinearLayout row = new LinearLayout(this);
                row.setOrientation(LinearLayout.HORIZONTAL);
                if (kids != null) {
                    for (int i = 0; i < kids.length(); i++) {
                        JSONObject ch = kids.optJSONObject(i);
                        if (ch == null) continue;
                        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(
                            ViewGroup.LayoutParams.WRAP_CONTENT, ViewGroup.LayoutParams.WRAP_CONTENT);
                        if (i > 0) lp.leftMargin = dp(gap);
                        row.addView(buildNode(ch, false), lp);
                    }
                }
                hsv.addView(row);
                return hsv;
            }

            case "card": {
                LinearLayout card = new LinearLayout(this);
                card.setOrientation(LinearLayout.VERTICAL);
                if (!id.isEmpty()) card.setContentDescription(id);
                int pad = optInt(props, "padding", 14);
                int gap = optInt(props, "gap", 8);
                int rad = optInt(props, "radius", 10);
                card.setPadding(dp(pad), dp(pad), dp(pad), dp(pad));
                card.setBackground(boxDrawable(bgSurface(), borderSubtle(), rad));
                final String click = props.optString("onClick", "");
                if (!click.isEmpty()) {
                    card.setOnClickListener(v -> dispatch(click, ""));
                }
                if (kids != null) {
                    for (int i = 0; i < kids.length(); i++) {
                        JSONObject ch = kids.optJSONObject(i);
                        if (ch == null) continue;
                        card.addView(buildNode(ch, true), makeChildParams(ch, true, i > 0 ? gap : 0));
                    }
                }
                return card;
            }

            case "text": {
                TextView tv = new TextView(this);
                tv.setText(text);
                if (!id.isEmpty()) tv.setContentDescription(id);
                tv.setTextSize(TypedValue.COMPLEX_UNIT_SP, optInt(props, "size", 15));
                tv.setTextColor(resolveColor(props.optString("color", "primary")));
                boolean bold = "true".equals(props.optString("bold", "false"));
                boolean mono = "true".equals(props.optString("mono", "false"));
                Typeface baseTf = mono ? Typeface.MONOSPACE : Typeface.DEFAULT;
                tv.setTypeface(baseTf, bold ? Typeface.BOLD : Typeface.NORMAL);
                if ("true".equals(props.optString("strike", "false"))) {
                    tv.setPaintFlags(tv.getPaintFlags() | Paint.STRIKE_THRU_TEXT_FLAG);
                }
                String align = props.optString("align", "left");
                if ("center".equals(align)) tv.setGravity(Gravity.CENTER_HORIZONTAL);
                else if ("right".equals(align)) tv.setGravity(Gravity.END);
                return tv;
            }

            case "badge": {
                TextView tv = new TextView(this);
                tv.setText(text);
                if (!id.isEmpty()) tv.setContentDescription(id);
                tv.setTextSize(TypedValue.COMPLEX_UNIT_SP, 11);
                tv.setTypeface(Typeface.MONOSPACE, Typeface.BOLD);
                String variant = props.optString("variant", "subtle");
                boolean solid = "solid".equals(variant);
                tv.setTextColor(solid ? accentFg() : textSecondary());
                tv.setBackground(boxDrawable(solid ? accentBg() : bgElevated(), borderSubtle(), 12));
                tv.setPadding(dp(8), dp(3), dp(8), dp(3));
                return tv;
            }

            case "button": {
                Button btn = new Button(this);
                btn.setText(text);
                btn.setAllCaps(false);
                if (!id.isEmpty()) btn.setContentDescription(id);
                String variant = props.optString("variant", "primary");
                boolean disabled = "true".equals(props.optString("disabled", "false"));
                btn.setEnabled(!disabled);
                btn.setMinHeight(dp(40));
                btn.setMinimumHeight(dp(40));
                btn.setPadding(dp(14), dp(8), dp(14), dp(8));
                btn.setTextSize(TypedValue.COMPLEX_UNIT_SP, 14);
                btn.setStateListAnimator(null);
                if ("primary".equals(variant)) {
                    btn.setTextColor(accentFg());
                    btn.setBackground(boxDrawable(accentBg(), 0, 8));
                } else if ("secondary".equals(variant)) {
                    btn.setTextColor(textPrimary());
                    btn.setBackground(boxDrawable(bgSurface(), borderStrong(), 8));
                } else {
                    btn.setTextColor(textSecondary());
                    btn.setBackground(boxDrawable(Color.TRANSPARENT, borderSubtle(), 8));
                }
                final String click = props.optString("onClick", "");
                btn.setOnClickListener(v -> {
                    String payload = "";
                    if (liveInputs.containsKey("todoInput")) payload = liveInputs.get("todoInput");
                    else if (liveInputs.containsKey("nameInput")) payload = liveInputs.get("nameInput");
                    dispatch(click, payload);
                });
                return btn;
            }

            case "chip": {
                TextView tv = new TextView(this);
                tv.setText(text);
                if (!id.isEmpty()) tv.setContentDescription(id);
                boolean sel = "true".equals(props.optString("selected", "false"));
                tv.setTextSize(TypedValue.COMPLEX_UNIT_SP, 13);
                tv.setTypeface(sel ? Typeface.DEFAULT_BOLD : Typeface.DEFAULT);
                tv.setTextColor(sel ? accentFg() : textPrimary());
                tv.setBackground(boxDrawable(sel ? accentBg() : bgSurface(), sel ? 0 : borderStrong(), 18));
                tv.setPadding(dp(14), dp(7), dp(14), dp(7));
                final String click = props.optString("onClick", "");
                tv.setOnClickListener(v -> dispatch(click, ""));
                return tv;
            }

            case "input": {
                EditText et = new EditText(this);
                final String fid = id.isEmpty() ? "input" : id;
                et.setContentDescription(fid);
                String curVal = text;
                liveInputs.put(fid, curVal);
                et.setText(curVal);
                et.setHint(props.optString("placeholder", ""));
                et.setTextColor(textPrimary());
                et.setHintTextColor(textMuted());
                et.setTextSize(TypedValue.COMPLEX_UNIT_SP, 14);
                et.setSingleLine(true);
                et.setPadding(dp(12), dp(10), dp(12), dp(10));
                et.setBackground(boxDrawable(bgPrimary(), borderStrong(), 8));
                final String onChange = props.optString("onChange", "");
                final String onSubmit = props.optString("onSubmit", "");
                et.addTextChangedListener(new TextWatcher() {
                    public void beforeTextChanged(CharSequence s, int a, int b, int c) {}
                    public void onTextChanged(CharSequence s, int a, int b, int c) {
                        liveInputs.put(fid, s.toString());
                    }
                    public void afterTextChanged(Editable s) {}
                });
                et.setOnFocusChangeListener((v, hasFocus) -> {
                    if (hasFocus) lastFocusedInputId = fid;
                    else if (!onChange.isEmpty()) dispatch(onChange, liveInputs.getOrDefault(fid, ""));
                });
                et.setImeOptions(EditorInfo.IME_ACTION_DONE);
                et.setOnEditorActionListener((v, actionId, event) -> {
                    String val = et.getText().toString();
                    liveInputs.put(fid, val);
                    if (!onSubmit.isEmpty()) {
                        dispatch(onSubmit, val);
                        return true;
                    }
                    if (!onChange.isEmpty()) {
                        dispatch(onChange, val);
                        return true;
                    }
                    return false;
                });
                return et;
            }

            case "checkbox": {
                CheckBox cb = new CheckBox(this);
                cb.setText(text);
                if (!id.isEmpty()) cb.setContentDescription(id);
                cb.setTextColor(textPrimary());
                cb.setChecked("true".equals(props.optString("checked", "false")));
                final String onToggle = props.optString("onToggle", "");
                cb.setOnClickListener(v -> dispatch(onToggle, cb.isChecked() ? "true" : "false"));
                return cb;
            }

            case "switch": {
                Switch sw = new Switch(this);
                sw.setText(text);
                if (!id.isEmpty()) sw.setContentDescription(id);
                sw.setTextColor(textPrimary());
                sw.setTextSize(TypedValue.COMPLEX_UNIT_SP, 14);
                sw.setChecked("true".equals(props.optString("checked", "false")));
                final String onToggle = props.optString("onToggle", "");
                sw.setOnClickListener(v -> dispatch(onToggle, sw.isChecked() ? "true" : "false"));
                return sw;
            }

            case "radioGroup": {
                RadioGroup rg = new RadioGroup(this);
                rg.setOrientation(RadioGroup.HORIZONTAL);
                if (!id.isEmpty()) rg.setContentDescription(id);
                String opts = props.optString("options", "");
                String sel = props.optString("selected", "");
                final String onSelect = props.optString("onSelect", "");
                for (String raw : opts.split("\\|")) {
                    if (raw.isEmpty()) continue;
                    String[] kv = raw.split(":", 2);
                    final String val = kv[0];
                    String lbl = kv.length > 1 ? kv[1] : kv[0];
                    RadioButton rb = new RadioButton(this);
                    rb.setText(lbl);
                    rb.setContentDescription(id + "_" + val);
                    rb.setTextColor(textPrimary());
                    rb.setChecked(val.equals(sel));
                    rb.setPadding(dp(4), dp(4), dp(12), dp(4));
                    rb.setOnClickListener(v -> dispatch(onSelect, val));
                    rg.addView(rb);
                }
                return rg;
            }

            case "slider": {
                LinearLayout wrap = new LinearLayout(this);
                wrap.setOrientation(LinearLayout.VERTICAL);
                int minV = optInt(props, "min", 0);
                int maxV = optInt(props, "max", 100);
                int curV = optInt(props, "value", minV);
                if (!text.isEmpty()) {
                    TextView lbl = new TextView(this);
                    lbl.setText(text + " (" + curV + ")");
                    lbl.setTextColor(textSecondary());
                    lbl.setTextSize(TypedValue.COMPLEX_UNIT_SP, 13);
                    wrap.addView(lbl);
                }
                SeekBar sb = new SeekBar(this);
                if (!id.isEmpty()) sb.setContentDescription(id);
                sb.setMax(Math.max(1, maxV - minV));
                sb.setProgress(Math.max(0, curV - minV));
                final String onChange = props.optString("onChange", "");
                sb.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener() {
                    public void onProgressChanged(SeekBar s, int p, boolean fromUser) {}
                    public void onStartTrackingTouch(SeekBar s) {}
                    public void onStopTrackingTouch(SeekBar s) {
                        dispatch(onChange, String.valueOf(minV + s.getProgress()));
                    }
                });
                wrap.addView(sb);
                return wrap;
            }

            case "progress": {
                LinearLayout wrap = new LinearLayout(this);
                wrap.setOrientation(LinearLayout.VERTICAL);
                int val = optInt(props, "value", 0);
                int maxV = Math.max(1, optInt(props, "max", 100));
                if (!text.isEmpty()) {
                    TextView lbl = new TextView(this);
                    lbl.setText(text);
                    lbl.setTextColor(textSecondary());
                    lbl.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12);
                    wrap.addView(lbl);
                }
                ProgressBar pb = new ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal);
                if (!id.isEmpty()) pb.setContentDescription(id);
                pb.setMax(maxV);
                pb.setProgress(val);
                wrap.addView(pb, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(10)));
                return wrap;
            }

            case "tabs": {
                LinearLayout tabRow = new LinearLayout(this);
                tabRow.setOrientation(LinearLayout.HORIZONTAL);
                tabRow.setBackground(boxDrawable(bgSurface(), borderSubtle(), 8));
                tabRow.setPadding(dp(4), dp(4), dp(4), dp(4));
                String items = props.optString("items", "");
                String active = props.optString("active", "");
                final String onSelect = props.optString("onSelect", "");
                for (String raw : items.split("\\|")) {
                    if (raw.isEmpty()) continue;
                    String[] kv = raw.split(":", 2);
                    final String tid = kv[0];
                    String tlbl = kv.length > 1 ? kv[1] : kv[0];
                    boolean sel = tid.equals(active);
                    TextView tv = new TextView(this);
                    tv.setText(tlbl);
                    tv.setContentDescription("tab_" + tid);
                    tv.setGravity(Gravity.CENTER);
                    tv.setTextSize(TypedValue.COMPLEX_UNIT_SP, 13);
                    tv.setTypeface(sel ? Typeface.DEFAULT_BOLD : Typeface.DEFAULT);
                    tv.setTextColor(sel ? accentFg() : textSecondary());
                    tv.setPadding(dp(8), dp(8), dp(8), dp(8));
                    if (sel) tv.setBackground(boxDrawable(accentBg(), 0, 6));
                    tv.setOnClickListener(v -> dispatch(onSelect, tid));
                    tabRow.addView(tv, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));
                }
                return tabRow;
            }

            case "listTile": {
                LinearLayout tile = new LinearLayout(this);
                tile.setOrientation(LinearLayout.HORIZONTAL);
                tile.setGravity(Gravity.CENTER_VERTICAL);
                if (!id.isEmpty()) tile.setContentDescription(id);
                boolean sel = "true".equals(props.optString("selected", "false"));
                tile.setPadding(dp(14), dp(12), dp(14), dp(12));
                tile.setBackground(boxDrawable(sel ? bgElevated() : bgSurface(), sel ? borderStrong() : borderSubtle(), 8));
                final String click = props.optString("onClick", "");
                if (!click.isEmpty()) tile.setOnClickListener(v -> dispatch(click, ""));

                LinearLayout col = new LinearLayout(this);
                col.setOrientation(LinearLayout.VERTICAL);
                TextView t1 = new TextView(this);
                t1.setText(text);
                t1.setTextSize(TypedValue.COMPLEX_UNIT_SP, 15);
                t1.setTypeface(Typeface.DEFAULT_BOLD);
                t1.setTextColor(textPrimary());
                col.addView(t1);
                String sub = props.optString("subtitle", "");
                if (!sub.isEmpty()) {
                    TextView t2 = new TextView(this);
                    t2.setText(sub);
                    t2.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12);
                    t2.setTextColor(textSecondary());
                    col.addView(t2);
                }
                tile.addView(col, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1f));

                String tr = props.optString("trailing", "");
                if (!tr.isEmpty()) {
                    TextView t3 = new TextView(this);
                    t3.setText(tr);
                    t3.setTypeface(Typeface.MONOSPACE);
                    t3.setTextSize(TypedValue.COMPLEX_UNIT_SP, 12);
                    t3.setTextColor(textSecondary());
                    tile.addView(t3);
                }
                return tile;
            }

            case "barChart": {
                String series = props.optString("series", "");
                int maxV = Math.max(1, optInt(props, "max", 100));
                int hDp = optInt(props, "height", 140);
                BarChartView chart = new BarChartView(this, series, maxV, accentBg(), borderSubtle(), textSecondary());
                if (!id.isEmpty()) chart.setContentDescription(id);
                chart.setMinimumHeight(dp(hDp));
                return chart;
            }

            case "divider": {
                View d = new View(this);
                d.setBackgroundColor(borderSubtle());
                boolean vert = "true".equals(props.optString("vertical", "false"));
                d.setLayoutParams(vert
                    ? new LinearLayout.LayoutParams(dp(1), ViewGroup.LayoutParams.MATCH_PARENT)
                    : new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, dp(1)));
                return d;
            }

            case "spacer": {
                View s = new View(this);
                int sz = optInt(props, "size", 8);
                s.setMinimumWidth(dp(sz));
                s.setMinimumHeight(dp(sz));
                return s;
            }

            default: {
                TextView tv = new TextView(this);
                tv.setText(text);
                tv.setTextColor(textPrimary());
                return tv;
            }
        }
    }

    private static final class BarChartView extends View {
        private final String[] labels;
        private final int[] values;
        private final int maxVal;
        private final Paint barPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Paint gridPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
        private final Paint labelPaint = new Paint(Paint.ANTI_ALIAS_FLAG);

        BarChartView(Context ctx, String series, int maxVal, int barColor, int gridColor, int labelColor) {
            super(ctx);
            this.maxVal = Math.max(1, maxVal);
            String[] parts = series.isEmpty() ? new String[0] : series.split("\\|");
            this.labels = new String[parts.length];
            this.values = new int[parts.length];
            for (int i = 0; i < parts.length; i++) {
                String[] kv = parts[i].split(":", 2);
                labels[i] = kv[0];
                try { values[i] = kv.length > 1 ? Integer.parseInt(kv[1]) : 0; }
                catch (Exception e) { values[i] = 0; }
            }
            barPaint.setColor(barColor);
            gridPaint.setColor(gridColor);
            gridPaint.setStrokeWidth(2f);
            labelPaint.setColor(labelColor);
            labelPaint.setTextSize(28f);
            labelPaint.setTextAlign(Paint.Align.CENTER);
        }

        @Override
        protected void onMeasure(int widthMeasureSpec, int heightMeasureSpec) {
            int w = MeasureSpec.getSize(widthMeasureSpec);
            int h = getSuggestedMinimumHeight();
            setMeasuredDimension(w, Math.max(h, 240));
        }

        @Override
        protected void onDraw(Canvas canvas) {
            super.onDraw(canvas);
            if (values.length == 0) return;
            float w = getWidth();
            float h = getHeight();
            float padTop = 24f;
            float padBottom = 48f;
            float chartH = Math.max(20f, h - padTop - padBottom);
            canvas.drawLine(0f, h - padBottom, w, h - padBottom, gridPaint);
            float slotW = w / values.length;
            float barW = slotW * 0.56f;
            for (int i = 0; i < values.length; i++) {
                float frac = Math.min(1f, Math.max(0f, values[i] / (float) maxVal));
                float bh = chartH * frac;
                float left = i * slotW + (slotW - barW) * 0.5f;
                float top = (h - padBottom) - bh;
                canvas.drawRoundRect(new RectF(left, top, left + barW, h - padBottom), 10f, 10f, barPaint);
                canvas.drawText(labels[i], i * slotW + slotW * 0.5f, h - 14f, labelPaint);
            }
        }
    }
}
