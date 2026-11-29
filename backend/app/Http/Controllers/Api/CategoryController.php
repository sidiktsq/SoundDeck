<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Category;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class CategoryController extends Controller
{
    /**
     * List all available categories.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $categories = Category::all()->map(function ($cat) use ($user) {
            $count = $user ? $cat->audioAssets()->where('user_id', $user->id)->count() : 0;
            return [
                'id' => $cat->id,
                'name' => $cat->name,
                'description' => $cat->description,
                'tracks_count' => $count,
            ];
        });

        return response()->json([
            'data' => $categories,
        ]);
    }
}
