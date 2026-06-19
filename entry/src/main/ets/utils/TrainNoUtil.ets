export class TrainNoUtil {
  static describe(trainNo: string): string {
    const prefix = trainNo.trim().toUpperCase().charAt(0)
    const descriptions: Record<string, string> = {
      'G': '高速动车组列车',
      'D': '动车组列车',
      'C': '城际动车组列车',
      'Z': '直达特快旅客列车',
      'T': '特快旅客列车',
      'K': '快速旅客列车',
      'Y': '旅游列车',
      'L': '临时旅客列车'
    }
    return descriptions[prefix] ?? '其他列车'
  }
}
