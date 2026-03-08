/*
 * SPDX-License-Identifier: GPL-3.0-only
 * MuseScore Studio - Android Application
 */
package org.musescore.app;

import android.app.Application;
import android.util.Log;

public class MuseScoreApplication extends Application {
    private static final String TAG = "MuseScore";

    @Override
    public void onCreate() {
        super.onCreate();
        Log.i(TAG, "MuseScore Application created");
    }
}
