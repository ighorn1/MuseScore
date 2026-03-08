/*
 * SPDX-License-Identifier: GPL-3.0-only
 * MuseScore Studio - Android Activity
 *
 * This is the main entry point for MuseScore on Android.
 * It extends QtActivity which handles the Qt/QML lifecycle.
 */
package org.musescore.app;

import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.util.Log;
import android.view.WindowManager;

import org.qtproject.qt.android.bindings.QtActivity;

public class MuseScoreActivity extends QtActivity {
    private static final String TAG = "MuseScore";

    @Override
    public void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        Log.i(TAG, "MuseScore Activity created");

        // Keep screen on while using the app
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);

        // Handle intent (e.g., opening a file)
        handleIntent(getIntent());
    }

    @Override
    protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        handleIntent(intent);
    }

    private void handleIntent(Intent intent) {
        if (intent == null) {
            return;
        }

        String action = intent.getAction();
        Uri data = intent.getData();

        if (Intent.ACTION_VIEW.equals(action) && data != null) {
            String filePath = data.toString();
            Log.i(TAG, "Opening file: " + filePath);
            nativeOpenFile(filePath);
        }
    }

    /**
     * Called from native code to get the screen DPI for proper scaling.
     */
    public float getScreenDpi() {
        return getResources().getDisplayMetrics().densityDpi;
    }

    /**
     * Called from native code to get the screen density scale factor.
     */
    public float getScreenDensity() {
        return getResources().getDisplayMetrics().density;
    }

    /**
     * Native method to pass file path to the C++ layer for opening.
     */
    private static native void nativeOpenFile(String filePath);
}
