<template>
  <div class="min-h-screen bg-gray-50 p-8">
    <div class="max-w-4xl mx-auto">

      <div class="flex justify-between items-center mb-6">
        <div>
          <Link href="/" class="text-sm text-muted hover:underline mb-2 inline-block">
            ← Back to Dashboard
          </Link>
          <h1 class="text-3xl font-bold text-highlighted">Categories</h1>
          <p class="mt-1 text-muted">{{ categories.length }} categories</p>
        </div>
        <UButton color="primary" @click="showCreateModal = true">
          + New Category
        </UButton>
      </div>

      <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
        <UCard v-for="category in categories" :key="category.id">
          <div class="flex justify-between items-center">
            <div class="flex items-center gap-3">
              <span
                class="inline-block w-5 h-5 rounded-full"
                :style="{ backgroundColor: category.color }"
              ></span>
              <h3 class="text-lg font-semibold text-highlighted">{{ category.name }}</h3>
            </div>
            <div class="flex gap-2">
              <UButton size="xs" color="neutral" variant="outline" @click="startEditing(category)">
                Edit
              </UButton>
              <UButton size="xs" color="error" variant="outline" @click="startDeleting(category)">
                Delete
              </UButton>
            </div>
          </div>
        </UCard>
      </div>

      <UModal v-model:open="showCreateModal">
        <template #content>
          <UCard>
            <h2 class="text-xl font-bold mb-4">New Category</h2>
            <UInput
              v-model="categoryForm.name"
              placeholder="Category name"
              class="w-full"
            />

            <div class="flex gap-3 mt-4">
              <button
                v-for="color in colorSwatches"
                :key="color"
                type="button"
                @click="categoryForm.color = color"
                class="w-8 h-8 rounded-full transition"
                :class="categoryForm.color === color ? 'ring-2 ring-cyan-400' : ''"
                :style="{ backgroundColor: color }"
              ></button>
            </div>

            <div class="flex justify-end gap-2 mt-6">
              <UButton color="neutral" variant="outline" @click="showCreateModal = false">
                Cancel
              </UButton>
              <UButton color="primary" :loading="categoryForm.processing" @click="submitCategory">
                Create
              </UButton>
            </div>
          </UCard>
        </template>
      </UModal>

      <UModal v-model:open="showEditModal">
        <template #content>
          <UCard>
            <h2 class="text-xl font-bold mb-4">Edit Category</h2>
            <UInput
              v-model="editForm.name"
              placeholder="Category name"
              class="w-full"
            />

            <div class="flex gap-3 mt-4">
              <button
                v-for="color in colorSwatches"
                :key="color"
                type="button"
                @click="editForm.color = color"
                class="w-8 h-8 rounded-full transition"
                :class="editForm.color === color ? 'ring-2 ring-cyan-400' : ''"
                :style="{ backgroundColor: color }"
              ></button>
            </div>

            <div class="flex justify-end gap-2 mt-6">
              <UButton color="neutral" variant="outline" @click="editingCategory = null">
                Cancel
              </UButton>
              <UButton color="primary" :loading="editForm.processing" @click="submitEdit">
                Update
              </UButton>
            </div>
          </UCard>
        </template>
      </UModal>

      <UModal v-model:open="showDeleteModal">
        <template #content>
          <UCard>
            <h2 class="text-xl font-bold mb-4">Delete Category</h2>
            <p>
              Are you sure you want to delete <strong>"{{ deletingCategory?.name }}"</strong>?
              This cannot be undone.
            </p>

            <div class="flex justify-end gap-2 mt-6">
              <UButton color="neutral" variant="outline" @click="deletingCategory = null">
                Cancel
              </UButton>
              <UButton color="error" @click="submitDelete">
                Delete
              </UButton>
            </div>
          </UCard>
        </template>
      </UModal>

       <div v-if="categories.length === 0" class="text-center py-12 text-muted">
          <p class="text-lg">No categories yet. Create one to get started!</p>
       </div>
    </div>
  </div>
</template>

<script setup>
import { ref, computed } from 'vue'
import { useForm, Link, usePage, router } from '@inertiajs/vue3'

defineProps({
  categories: Array
})

const page = usePage()
const toast = useToast()

router.on('success', () => {
  const flash = page.props.flash
  if (flash.notice) {
    toast.add({ title: flash.notice, color: 'success'})
  }
  if (flash.alert) {
    toast.add({ title: flash.alert, color: 'error'})
  }
})

const colorSwatches = [
  '#10B981',
  '#EF4444',
  '#F59E0B',
  '#3B82F6',
  '#8B5CF6',
  '#EC4899',
  '#06B6D4',
  '#64748B'
]
const showCreateModal = ref(false)

const categoryForm = useForm({
  name: '',
  color: colorSwatches[0]
})

const submitCategory = () => {
  categoryForm.post('/categories', {
    onSuccess: () => {
      categoryForm.reset()
      showCreateModal.value = false
    }
  })
}

const editingCategory = ref(null)

const editForm = useForm({
  name: '',
  color: colorSwatches[0]
})

const showEditModal = computed({
  get: () => editingCategory.value !== null,
  set: (value) => {
    if (!value) editingCategory.value = null
  }
})

const startEditing = (category) => {
  editingCategory.value = category
  editForm.name = category.name
  editForm.color = catgory.color
}

const submitEdit = () => {
  editForm.patch(`/categories/${editingCategory.value.id}`, {
    onSuccess: () => {
      editingCategory.value = null
    }
  })
}

const deletingCategory = ref(null)

const showDeleteModal = computed({
  get: () => deletingCategory.value !== null,
  set: (value) => {
    if (!value) deletingCategory.value = null
  }
})

const startDeleting = (category) => {
  deletingCategory.value = category
}

const submitDelete = () => {
  router.delete(`/categories/${deletingCategory.value.id}`, {
    onSuccess: () => {
      deletingCategory.value = null
    }
  })
}
</script>
