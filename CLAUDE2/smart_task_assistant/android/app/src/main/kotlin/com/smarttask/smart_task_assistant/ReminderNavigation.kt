package com.smarttask.smart_task_assistant

import android.app.PendingIntent
import android.content.Context
import android.content.Intent

fun reminderOpenIntent(context: Context, taskId: String? = null): PendingIntent {
    val intent = Intent(context, MainActivity::class.java).apply {
        flags = Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
        // Extras 不参与 PendingIntent 匹配，按任务区分点击目标。
        action = "${context.packageName}.OPEN_REMINDER.${taskId.orEmpty()}"
        if (taskId != null) putExtra("reminder_task_id", taskId)
    }
    return PendingIntent.getActivity(
        context, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
    )
}
