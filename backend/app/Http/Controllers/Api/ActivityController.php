<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ActivityLog;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ActivityController extends Controller
{
    /**
     * List user activity logs with optional filtering.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $query = ActivityLog::where('user_id', $user->id);

        if ($request->filled('category') && $request->query('category') !== 'all') {
            $cat = $request->query('category');
            if ($cat === 'conversion') {
                $query->where('action', 'like', '%convert%');
            } elseif ($cat === 'upload') {
                $query->where('action', 'like', '%upload%');
            } elseif ($cat === 'deletion') {
                $query->where('action', 'like', '%delete%');
            } else {
                $query->where('action', 'like', "%{$cat}%");
            }
        }

        if ($request->filled('date')) {
            $dateFilter = $request->query('date');
            if ($dateFilter === 'today') {
                $query->whereDate('created_at', today());
            } elseif ($dateFilter === 'week') {
                $query->where('created_at', '>=', now()->subDays(7));
            } elseif ($dateFilter === 'month') {
                $query->where('created_at', '>=', now()->subDays(30));
            }
        }

        $activities = $query->orderBy('created_at', 'desc')->get();

        return response()->json([
            'data' => $activities,
            'summary' => [
                'total_syncs' => $activities->where('action', 'upload_completed')->count(),
                'conversions' => $activities->where('action', 'audio_converted')->count(),
                'total' => $activities->count(),
            ],
        ]);
    }
}
