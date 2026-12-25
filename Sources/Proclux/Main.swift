import Foundation

@main
struct Main {
    static func main() {
        do {
            let params = try ParamParser.parse()
            let table = try ProcessBuilder.buildTable(params: params)

            try ProcessPrinter.render(table)
        } catch {
            print("Failed to read the processes information")
        }
    }
}
